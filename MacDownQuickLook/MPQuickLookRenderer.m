#import "MPQuickLookRenderer.h"
#import <hoedown/escape.h>
#import <hoedown/html.h>


enum { MPHeadingLevels = 6 };

typedef struct {
    void (*htmlHeader)(hoedown_buffer *, const hoedown_buffer *, int,
                       const hoedown_renderer_data *);
    hoedown_renderer *toc;
    hoedown_buffer *items;
    int levels[MPHeadingLevels];
    int depth;
} MPPreviewOutline;

// Use the same heading events for the body and the outline so their numbered
// anchors stay in sync, including headings inside block quotes and lists.
static void MPPreviewHeader(hoedown_buffer *output, const hoedown_buffer *content,
                            int level, const hoedown_renderer_data *data)
{
    hoedown_html_renderer_state *state = data->opaque;
    MPPreviewOutline *outline = state->opaque;
    outline->htmlHeader(output, content, level, data);

    // Collapse skipped levels without adding empty list items.
    while (outline->depth && outline->levels[outline->depth - 1] >= level)
        outline->depth--;
    outline->levels[outline->depth++] = level;

    hoedown_renderer_data tocData = { outline->toc->opaque };
    outline->toc->header(outline->items, content, outline->depth, &tocData);
}

static NSString *MPInsertTableOfContents(NSString *body, MPPreviewOutline *outline)
{
    // Match complete rendered paragraphs so inline mentions and code survive.
    NSRegularExpression *marker = [NSRegularExpression
        regularExpressionWithPattern:@"<p>\\s*\\[toc\\]\\s*</p>"
                             options:NSRegularExpressionCaseInsensitive error:NULL];
    NSRange range = NSMakeRange(0, body.length);
    NSUInteger count = [marker numberOfMatchesInString:body options:0 range:range];
    if (!count)
        return body;

    hoedown_renderer_data tocData = { outline->toc->opaque };
    outline->toc->doc_footer(outline->items, 0, &tocData);
    NSString *toc = @"";
    if (outline->items->size)
    {
        NSString *items = [[NSString alloc] initWithBytes:outline->items->data
                                                   length:outline->items->size
                                                 encoding:NSUTF8StringEncoding];
        // Keep footnote links and their unique IDs only in the original heading.
        items = [items stringByReplacingOccurrencesOfString:@"<sup id=\"fnref[0-9]+\">.*?</sup>"
                                                withString:@""
                                                   options:NSRegularExpressionSearch
                                                     range:NSMakeRange(0, items.length)];
        toc = [NSString stringWithFormat:@"<nav class=\"toc\">%@</nav>", items];
    }
    // Repeated markers must not multiply a large outline without bound.
    if (count > 1 && toc.length > (16 * 1024 * 1024) / count)
        return body;
    return [marker stringByReplacingMatchesInString:body options:0 range:range
        withTemplate:[NSRegularExpression escapedTemplateForString:toc]];
}


// Keep Quick Look self-contained. Link labels are already rendered HTML,
// whereas image descriptions arrive as unescaped Markdown text.
static int MPPreviewLink(hoedown_buffer *output, const hoedown_buffer *content,
                         const hoedown_buffer *link, const hoedown_buffer *title,
                         const hoedown_renderer_data *data)
{
    HOEDOWN_BUFPUTSL(output, "<span class=\"link\">");
    if (content)
        hoedown_buffer_put(output, content->data, content->size);
    HOEDOWN_BUFPUTSL(output, "</span>");
    return 1;
}

static int MPPreviewImage(hoedown_buffer *output, const hoedown_buffer *link,
                          const hoedown_buffer *title, const hoedown_buffer *alt,
                          const hoedown_renderer_data *data)
{
    if (alt && alt->size)
    {
        HOEDOWN_BUFPUTSL(output, "<span class=\"image\">");
        hoedown_escape_html(output, alt->data, alt->size, 0);
        HOEDOWN_BUFPUTSL(output, "</span>");
    }
    return 1;
}


@implementation MPQuickLookRenderer

+ (NSData *)previewForFileAtURL:(NSURL *)url error:(NSError **)error
{
    // Bound both file I/O and parser recursion for previews triggered by Finder.
    const NSUInteger limit = 4 * 1024 * 1024;
    NSFileHandle *file = [NSFileHandle fileHandleForReadingFromURL:url error:error];
    NSData *input = [file readDataUpToLength:limit + 1 error:error];
    [file closeAndReturnError:NULL];
    if (!input)
        return nil;
    if (input.length > limit)
    {
        if (error)
            *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                         code:NSFileReadTooLargeError userInfo:nil];
        return nil;
    }

    NSBundle *bundle = [NSBundle bundleForClass:self];
    NSURL *templateURL = [bundle URLForResource:@"Preview" withExtension:@"html"];
    NSString *page = [NSString stringWithContentsOfURL:templateURL
                                             encoding:NSUTF8StringEncoding error:error];
    if (!page)
        return nil;

    NSString *source = [[NSString alloc] initWithData:input encoding:NSUTF8StringEncoding];
    if (!source)
    {
        if (error)
            *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                         code:NSFileReadInapplicableStringEncodingError
                                     userInfo:nil];
        return nil;
    }
    NSRange token = [source rangeOfString:@"[toc]" options:NSCaseInsensitiveSearch];
    BOOL hasTOC = token.location != NSNotFound;
    hoedown_renderer *renderer = hoedown_html_renderer_new(
        HOEDOWN_HTML_ESCAPE, hasTOC ? MPHeadingLevels : 0);
    MPPreviewOutline outline = {0};
    if (hasTOC)
    {
        outline.htmlHeader = renderer->header;
        outline.toc = hoedown_html_toc_renderer_new(MPHeadingLevels);
        outline.items = hoedown_buffer_new(1024);
        ((hoedown_html_renderer_state *)renderer->opaque)->opaque = &outline;
        renderer->header = MPPreviewHeader;
    }
    renderer->link = MPPreviewLink;
    renderer->image = MPPreviewImage;
    renderer->autolink = NULL;
    hoedown_extensions extensions = HOEDOWN_EXT_TABLES | HOEDOWN_EXT_FENCED_CODE |
        HOEDOWN_EXT_FOOTNOTES | HOEDOWN_EXT_STRIKETHROUGH;
    hoedown_document *document = hoedown_document_new(renderer, extensions, 32);
    hoedown_buffer *output = hoedown_buffer_new(1024);
    hoedown_document_render(document, output, input.bytes, input.length);
    NSString *body = [[NSString alloc] initWithBytes:output->data length:output->size
                                            encoding:NSUTF8StringEncoding];
    hoedown_buffer_free(output);
    hoedown_document_free(document);
    hoedown_html_renderer_free(renderer);

    if (hasTOC)
    {
        if (body)
            body = MPInsertTableOfContents(body, &outline);
        hoedown_buffer_free(outline.items);
        hoedown_html_renderer_free(outline.toc);
    }
    if (!body)
    {
        if (error)
            *error = [NSError errorWithDomain:NSCocoaErrorDomain
                                         code:NSFileReadCorruptFileError userInfo:nil];
        return nil;
    }
    page = [page stringByReplacingOccurrencesOfString:@"{{body}}" withString:body];
    return [page dataUsingEncoding:NSUTF8StringEncoding];
}

@end
