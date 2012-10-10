//
//  DSResourceManager.h
//  Chapter5
//
//  Created by Luca Paolo Sotgiu on 4/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSTypes.h"
#import "GLKit/GLKit.h"


@interface DSResourceManager : NSObject
{
    NSMutableData* m_imageData;
    DSTextureDescription m_textureDescription;
    BOOL m_hasPvrHeader;
}


// Singleton Instance
+ (DSResourceManager *)  getInstance;
- (DSTextureDescription) loadPvrImage:(NSString *)fileName;
- (DSTextureDescription) loadPngImage:(NSString *)fileName;
- (DSTextureDescription) loadQuartzImage:(NSString *)fileName;
- (DSTextureDescription) loadQuartzPotImage:(NSString *)fileName;
- (DSTextureDescription) generateQuartzCircle;
- (void *) getImageDataPointer;
- (void) getImageData:(GLubyte **)destPointer;
- (GLKVector2) getImageSize;
- (GLenum) getCompressionFormat;
- (GLint) getBitsPerPixel;
- (void) unloadImage;
- (unsigned int) NextPot:(unsigned int )n;
- (void) reverseImageData;

@end
