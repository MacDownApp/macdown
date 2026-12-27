#import <XCTest/XCTest.h>
#import "MPQuickLookRenderer.h"


@interface MPQuickLookRendererTests : XCTestCase
@property (strong) NSURL *fileURL;
@end


@implementation MPQuickLookRendererTests

- (void)setUp
{
    [super setUp];
    NSString *name = [NSUUID.UUID.UUIDString stringByAppendingPathExtension:@"md"];
    self.fileURL = [NSURL fileURLWithPath:[NSTemporaryDirectory()
                                          stringByAppendingPathComponent:name]];
}

- (void)tearDown
{
    [[NSFileManager defaultManager] removeItemAtURL:self.fileURL error:NULL];
    [super tearDown];
}

- (NSString *)previewForMarkdown:(NSString *)markdown
{
    XCTAssertTrue([markdown writeToURL:self.fileURL atomically:YES
                              encoding:NSUTF8StringEncoding error:NULL]);
    NSError *error = nil;
    NSData *data = [MPQuickLookRenderer previewForFileAtURL:self.fileURL error:&error];
    XCTAssertNil(error);
    XCTAssertNotNil(data);
    return [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
}

- (void)testEmbeddedExtension
{
    NSBundle *app = [NSBundle mainBundle];
    NSURL *url = [app.builtInPlugInsURL URLByAppendingPathComponent:@"MacDownQuickLook.appex"];
    NSBundle *plugin = [NSBundle bundleWithURL:url];
    XCTAssertEqualObjects(plugin.bundleIdentifier,
                          [app.bundleIdentifier stringByAppendingString:@".quicklook"]);
    XCTAssertEqualObjects(plugin.infoDictionary[@"CFBundleVersion"],
                          app.infoDictionary[@"CFBundleVersion"]);
    XCTAssertNotNil([plugin URLForResource:@"Preview" withExtension:@"html"]);
    NSDictionary *extension = plugin.infoDictionary[@"NSExtension"];
    XCTAssertEqualObjects(extension[@"NSExtensionPointIdentifier"], @"com.apple.quicklook.preview");
    NSDictionary *attributes = extension[@"NSExtensionAttributes"];
    XCTAssertEqualObjects(attributes[@"QLIsDataBasedPreview"], @YES);
    XCTAssertEqualObjects(attributes[@"QLSupportedContentTypes"], @[@"net.daringfireball.markdown"]);
}

- (void)testFormattedMarkdown
{
    NSString *page = [self previewForMarkdown:
        @"\uFEFF# 快速查看\n\n- **first**\n- ~~second~~\n\n"
        @"| A | B |\n| --- | --- |\n| 1 | 2 |\n\n"
        @"```c\nx < y\n```\n\nText[^1]\n\n[^1]: Note\n"];
    XCTAssertTrue([page containsString:@"<h1>快速查看</h1>"]);
    XCTAssertTrue([page containsString:@"<strong>first</strong>"]);
    XCTAssertTrue([page containsString:@"<del>second</del>"]);
    XCTAssertTrue([page containsString:@"<table>"]);
    XCTAssertTrue([page containsString:@"<pre><code class=\"language-c\">x &lt; y"]);
    XCTAssertTrue([page containsString:@"class=\"footnotes\""]);
}

- (void)testSelfContainedPreview
{
    NSString *page = [self previewForMarkdown:
        @"<script>alert(1)</script>\n\n![A & B](https://example.com/a.png)\n\n"
        @"[**label**](file:///tmp/data)\n\n[link](javascript:example)"];
    XCTAssertTrue([page containsString:@"default-src 'none'"]);
    XCTAssertTrue([page containsString:@"&lt;script&gt;"]);
    XCTAssertTrue([page containsString:@"A &amp; B"]);
    XCTAssertTrue([page containsString:@"<strong>label</strong>"]);
    XCTAssertFalse([page containsString:@"<script"]);
    XCTAssertFalse([page containsString:@"<img"]);
    XCTAssertFalse([page containsString:@"example.com"]);
    XCTAssertFalse([page containsString:@"file:"]);
    XCTAssertFalse([page containsString:@"javascript:"]);
}

- (void)testTableOfContents
{
    NSString *page = [self previewForMarkdown:
        @"# 文档\n\n[toc]\n\n## 重复\n\n### 小节\n\n## 重复\n"];
    XCTAssertFalse([page containsString:@"[toc]"]);
    XCTAssertTrue([page containsString:@"<nav class=\"toc\">"]);
    XCTAssertTrue([page containsString:@"<a href=\"#toc_0\">文档</a>"]);
    XCTAssertTrue([page containsString:@"<h1 id=\"toc_0\">文档</h1>"]);
    XCTAssertTrue([page containsString:@"<h2 id=\"toc_3\">重复</h2>"]);
    NSString *nested = @"<a href=\"#toc_1\">重复</a><ul><li>"
                       @"<a href=\"#toc_2\">小节</a></li></ul></li>"
                       @"<li><a href=\"#toc_3\">重复</a>";
    XCTAssertTrue([[page stringByReplacingOccurrencesOfString:@"\n" withString:@""]
                   containsString:nested]);
}

- (void)testTableOfContentsOnlyReplacesStandaloneParagraphs
{
    NSString *page = [self previewForMarkdown:
        @"  [ToC]  \n\n# Header\n\nText [toc] here\n\n`[TOC]`\n\n"
        @"```md\n[toc]\n# Not a heading\n```\n\n[TOC]\n"];
    XCTAssertEqual([page componentsSeparatedByString:@"<nav class=\"toc\">"].count, 3u);
    XCTAssertTrue([page containsString:@"Text [toc] here"]);
    XCTAssertTrue([page containsString:@"<code>[TOC]</code>"]);
    XCTAssertTrue([page containsString:@"[toc]\n# Not a heading"]);
    XCTAssertFalse([page containsString:@"#toc_1"]);
}

- (void)testOutlineHandlesSkippedLevelsAndFormattedTitles
{
    NSString *page = [self previewForMarkdown:
        @"[TOC]\n\n### $1 & `item`\n\n###### [链接](https://example.com)\n\n"
        @"Overview\n========\n\n## <script>alert(1)</script>\n"];
    XCTAssertTrue([page containsString:@"<a href=\"#toc_0\">$1 &amp; <code>item</code></a>"]);
    XCTAssertTrue([page containsString:@"<h6 id=\"toc_1\">"]);
    XCTAssertTrue([page containsString:@"<a href=\"#toc_2\">Overview</a>"]);
    XCTAssertTrue([page containsString:@"<a href=\"#toc_3\">&lt;script&gt;"]);
    XCTAssertFalse([page containsString:@"example.com"]);
    XCTAssertFalse([page containsString:@"<script"]);
    XCTAssertEqual([page componentsSeparatedByString:@"<ul>"].count, 4u);
    XCTAssertEqual([page componentsSeparatedByString:@"</ul>"].count, 4u);
}

- (void)testTableOfContentsWithoutHeadings
{
    NSString *page = [self previewForMarkdown:@"[toc]\n\nOnly text."];
    XCTAssertFalse([page containsString:@"[toc]"]);
    XCTAssertFalse([page containsString:@"<nav"]);
    XCTAssertTrue([page containsString:@"<p>Only text.</p>"]);
}

- (void)testTableOfContentsKeepsFootnotesInTheDocument
{
    NSString *page = [self previewForMarkdown:
        @"[toc]\n\n# Title[^1]\n\n> ## Quote\n\n## End\n\n[^1]: Note\n"];
    XCTAssertTrue([page containsString:@"<a href=\"#toc_0\">Title</a>"]);
    XCTAssertEqual([page componentsSeparatedByString:@"id=\"fnref1\""].count, 2u);
    XCTAssertTrue([page containsString:@"<a href=\"#toc_1\">Quote</a>"]);
    XCTAssertTrue([page containsString:@"<h2 id=\"toc_2\">End</h2>"]);
}

- (void)testEmptyDocument
{
    XCTAssertTrue([[self previewForMarkdown:@""] containsString:@"<body></body>"]);
}

- (void)testMissingFile
{
    NSError *error = nil;
    XCTAssertNil([MPQuickLookRenderer previewForFileAtURL:self.fileURL error:&error]);
    XCTAssertNotNil(error);
}

- (void)testInvalidEncoding
{
    NSData *data = [NSData dataWithBytes:"\xff" length:1];
    XCTAssertTrue([data writeToURL:self.fileURL atomically:YES]);
    NSError *error = nil;
    XCTAssertNil([MPQuickLookRenderer previewForFileAtURL:self.fileURL error:&error]);
    XCTAssertEqual(error.code, NSFileReadInapplicableStringEncodingError);
}

- (void)testOversizedDocument
{
    NSData *data = [NSMutableData dataWithLength:4 * 1024 * 1024 + 1];
    XCTAssertTrue([data writeToURL:self.fileURL atomically:YES]);
    NSError *error = nil;
    XCTAssertNil([MPQuickLookRenderer previewForFileAtURL:self.fileURL error:&error]);
    XCTAssertEqual(error.code, NSFileReadTooLargeError);
}

@end
