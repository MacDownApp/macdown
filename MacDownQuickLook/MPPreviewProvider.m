#import <Quartz/Quartz.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import "MPQuickLookRenderer.h"


@interface MPPreviewProvider : QLPreviewProvider <QLPreviewingController>
@end


@implementation MPPreviewProvider

- (void)providePreviewForFileRequest:(QLFilePreviewRequest *)request
                   completionHandler:(void (^)(QLPreviewReply *, NSError *))handler
{
    NSURL *url = request.fileURL;
    QLPreviewReply *reply = [[QLPreviewReply alloc]
        initWithDataOfContentType:UTTypeHTML
                      contentSize:CGSizeMake(800, 700)
                dataCreationBlock:^NSData *(QLPreviewReply *preview, NSError **error) {
        return [MPQuickLookRenderer previewForFileAtURL:url error:error];
    }];
    handler(reply, nil);
}

@end
