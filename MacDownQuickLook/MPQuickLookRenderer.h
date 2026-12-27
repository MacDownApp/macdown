#import <Foundation/Foundation.h>

@interface MPQuickLookRenderer : NSObject

+ (NSData *)previewForFileAtURL:(NSURL *)url error:(NSError **)error;

@end
