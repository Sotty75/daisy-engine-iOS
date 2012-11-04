//
//  DSResourceManager.m
//  Chapter5
//
//  Created by Luca Paolo Sotgiu on 4/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSResourceManager.h"
#import "PVRTGlobal.h"
#import "PVRTTexture.h"

@implementation DSResourceManager

- (DSTextureDescription) loadPngImage:(NSString *)fileName
{
    @synchronized(self)
    {
        NSString *filePath = [[NSBundle mainBundle] pathForResource:fileName ofType:@"png"];
        UIImage *uiImage = [UIImage imageWithContentsOfFile:filePath];
        CGImageRef cgImage =  uiImage.CGImage;
        CFMutableDataRef dataRef = CFDataCreateMutableCopy(0, 0, CGDataProviderCopyData(CGImageGetDataProvider(cgImage)));
        m_imageData = [NSMutableData dataWithData:(NSMutableData*) dataRef];
        CFRelease(dataRef);
        m_textureDescription.Size.x = CGImageGetWidth(cgImage);
        m_textureDescription.Size.y = CGImageGetHeight(cgImage);
        
        CGImageAlphaInfo test = CGImageGetAlphaInfo(cgImage);

        bool hasAlpha = YES;
        
        if (test == kCGImageAlphaNone
            || test == kCGImageAlphaNoneSkipFirst
            || test == kCGImageAlphaNoneSkipLast)
        {
            hasAlpha = NO;
        }

        CGColorSpaceRef colorSpace = CGImageGetColorSpace(cgImage);
        
        switch (CGColorSpaceGetModel(colorSpace))
        {
            case kCGColorSpaceModelMonochrome:
                m_textureDescription.Format = hasAlpha ? DS_TEXTURE_FORMAT_GRAY_ALPHA : DS_TEXTURE_FORMAT_GRAY;
                break;
            case kCGColorSpaceModelRGB:
                m_textureDescription.Format = hasAlpha ? DS_TEXTURE_FORMAT_RGBA : DS_TEXTURE_FORMAT_RGB;
                break;
            default:
                NSLog(@"Unsupported Color Space for texture: %@", fileName);
                break;
        }
        
        m_textureDescription.BitsPerComponent = CGImageGetBitsPerComponent(cgImage);
        m_textureDescription.BytesPerPixel = CGImageGetBitsPerPixel(cgImage)/8;
        
        [self reverseImageData];
        
        return m_textureDescription;
    }
}

- (DSTextureDescription) loadPvrImage:(NSString *)fileName
{
    @synchronized(self)
    {
        NSString *filePath = [[NSBundle mainBundle] pathForResource:fileName ofType:@"pvr"];
        
        m_imageData = [NSMutableData dataWithContentsOfFile:filePath];
        m_hasPvrHeader = YES;
        
        PVRTextureHeaderV3 *header = (PVRTextureHeaderV3*)[m_imageData bytes];
        
        m_textureDescription.Size.x = header->u32Width;
        m_textureDescription.Size.y = header->u32Height;
        m_textureDescription.MipCount = header->u32MIPMapCount;
        
        switch (header->u64PixelFormat)
        {
            case ePVRTPF_PVRTCI_2bpp_RGB:
                m_textureDescription.Format = DS_TEXTURE_FORMAT_PVRTC_RGB2;
                break;
            case ePVRTPF_PVRTCI_2bpp_RGBA:
                m_textureDescription.Format = DS_TEXTURE_FORMAT_PVRTC_RGBA2;
                break;
            case ePVRTPF_PVRTCI_4bpp_RGB:
                m_textureDescription.Format = DS_TEXTURE_FORMAT_PVRTC_RGB4;
                break;
            case ePVRTPF_PVRTCI_4bpp_RGBA:
                m_textureDescription.Format = DS_TEXTURE_FORMAT_PVRTC_RGBA4;
                break;
            default:
                NSLog(@"Unsupported PVR Image: %@", fileName);
                break;
        }
        
        return m_textureDescription;
    }
}

- (DSTextureDescription) loadQuartzImage:(NSString *)fileName
{
    @synchronized(self)
    {
        NSString *basePath = [NSString stringWithUTF8String:[fileName UTF8String]];
        NSString *resourcePath = [[NSBundle mainBundle] resourcePath];
        NSString *fullPath = [resourcePath stringByAppendingPathComponent:basePath];
        UIImage *uiImage = [UIImage imageWithContentsOfFile:fullPath];
        CGImageRef cgImage =  uiImage.CGImage;
        m_textureDescription.Size.x = CGImageGetWidth(cgImage);
        m_textureDescription.Size.y = CGImageGetHeight(cgImage);
        m_textureDescription.BitsPerComponent = 8;
        m_textureDescription.BytesPerPixel = 4;
        m_textureDescription.Format = DS_TEXTURE_FORMAT_RGBA;
        m_textureDescription.MipCount = 1;
        m_hasPvrHeader = NO;
        
        int bpp = m_textureDescription.BitsPerComponent / 2;
        int byteCount = m_textureDescription.Size.x * m_textureDescription.Size.y * bpp;
        unsigned char *data = (unsigned char*)calloc(byteCount, 1);
        
        
        CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
        CGBitmapInfo bitmapInfo = kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big;
        CGContextRef context = CGBitmapContextCreate(data,
                                                     m_textureDescription.Size.x,
                                                     m_textureDescription.Size.y,
                                                     m_textureDescription.BitsPerComponent,
                                                     bpp * m_textureDescription.Size.x,
                                                     colorSpace, bitmapInfo);
        CGColorSpaceRelease(colorSpace);
        CGRect rect = CGRectMake(0, 0, m_textureDescription.Size.x, m_textureDescription.Size.y);
        CGContextDrawImage(context, rect, uiImage.CGImage);
        CGContextRelease(context);
        
        
        m_imageData = [NSMutableData dataWithBytesNoCopy:data length:byteCount freeWhenDone:YES];
        
        [self reverseImageData];
        
        return m_textureDescription;
    }
}

- (DSTextureDescription) loadQuartzPotImage:(NSString *)fileName
{
    @synchronized(self)
    {
        NSString *basePath = [NSString stringWithUTF8String:[fileName UTF8String]];
        NSString *resourcePath = [[NSBundle mainBundle] resourcePath];
        NSString *fullPath = [resourcePath stringByAppendingPathComponent:basePath];
        UIImage *uiImage = [UIImage imageWithContentsOfFile:fullPath];
        CGImageRef cgImage =  uiImage.CGImage;
        
        m_textureDescription.OriginalSize.x = CGImageGetWidth(cgImage);
        m_textureDescription.OriginalSize.y = CGImageGetHeight(cgImage);
        m_textureDescription.Size.x = [self NextPot:m_textureDescription.OriginalSize.x];
        m_textureDescription.Size.y = [self NextPot:m_textureDescription.OriginalSize.y];
        m_textureDescription.BitsPerComponent = 8;
        m_textureDescription.BytesPerPixel = 4;
        m_textureDescription.Format = DS_TEXTURE_FORMAT_RGBA;
        
        int bpp = m_textureDescription.BitsPerComponent / 2;
        int byteCount = m_textureDescription.Size.x * m_textureDescription.Size.y * bpp;
        unsigned char *data = (unsigned char*)calloc(byteCount, 1);
        
        
        CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
        CGBitmapInfo bitmapInfo = kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big;
        CGContextRef context = CGBitmapContextCreate(data,
                                                     m_textureDescription.Size.x,
                                                     m_textureDescription.Size.y,
                                                     m_textureDescription.BitsPerComponent,
                                                     bpp * m_textureDescription.Size.x,
                                                     colorSpace, bitmapInfo);
        CGColorSpaceRelease(colorSpace);
        CGRect rect = CGRectMake(0, 0, m_textureDescription.Size.x, m_textureDescription.Size.y);
        CGContextDrawImage(context, rect, uiImage.CGImage);
        CGContextRelease(context);
        
        
        m_imageData = [NSMutableData dataWithBytesNoCopy:data length:byteCount freeWhenDone:YES];
        
        [self reverseImageData];
        
        return m_textureDescription;
    }
}

- (DSTextureDescription) generateQuartzCircle
{
    @synchronized(self)
    {
        m_textureDescription.Size.x = 256;
        m_textureDescription.Size.y = 256;
        m_textureDescription.BitsPerComponent = 8;
        m_textureDescription.Format = DS_TEXTURE_FORMAT_RGBA;
        
        int bpp = m_textureDescription.BitsPerComponent / 2;
        int byteCount = m_textureDescription.Size.x * m_textureDescription.Size.y * bpp;
        unsigned char *data = (unsigned char*)calloc(byteCount, 1);
        
        
        CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
        CGBitmapInfo bitmapInfo = kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big;
        CGContextRef context = CGBitmapContextCreate(data,
                                                     m_textureDescription.Size.x,
                                                     m_textureDescription.Size.y,
                                                     m_textureDescription.BitsPerComponent,
                                                     bpp * m_textureDescription.Size.x,
                                                     colorSpace, bitmapInfo);
        CGColorSpaceRelease(colorSpace);
        CGRect rect = CGRectMake(5, 5, 246, 246);
        CGContextSetRGBFillColor(context, 0, 0, 1, 1);
        CGContextFillEllipseInRect(context, rect);
        CGContextRelease(context);
        
        m_imageData = [NSMutableData dataWithBytesNoCopy:data length:byteCount freeWhenDone:YES];
        
        return m_textureDescription;
    }
}

- (void *) getImageDataPointer
{
    @synchronized(self)
    {
        if (!m_hasPvrHeader)
        {
            return (void*)[m_imageData bytes];
        }
        
        PVRTextureHeaderV3 *header = (PVRTextureHeaderV3*)[m_imageData bytes];
        char *data = (char*)[m_imageData bytes];
        return data + PVRTEX3_HEADERSIZE + header->u32MetaDataSize;
    }
}

- (void) getImageData:(GLubyte **)destPointer
{
    @synchronized(self)
    {
        if (*destPointer != NULL)
            free(*destPointer);
        
        if (!m_hasPvrHeader)
        {
            (*destPointer) = (GLubyte*)malloc(m_imageData.length);
            memcpy(*destPointer, [m_imageData bytes], m_imageData.length);
        }
        else
        {
            PVRTextureHeaderV3 *header = (PVRTextureHeaderV3*)[m_imageData bytes];
            GLuint headerSize = PVRTEX3_HEADERSIZE + (GLuint)header->u32MetaDataSize;
            (*destPointer) = (GLubyte*)malloc(m_imageData.length - headerSize);
            memcpy(*destPointer, (GLubyte*)[m_imageData bytes] + headerSize, m_imageData.length - headerSize);
        }
        
        return;
    }
}


- (GLKVector2) getImageSize
{
    @synchronized(self)
    {
        return m_textureDescription.Size;
    }
}

- (void) unloadImage
{
    @synchronized(self)
    {
        m_imageData = nil;
        m_hasPvrHeader = NO;
        m_textureDescription.Format = DS_TEXTURE_FORMAT_UNKNOWN;
        m_textureDescription.BitsPerComponent = 0;
        m_textureDescription.BytesPerPixel = 0;
        m_textureDescription.MipCount = 0;
        m_textureDescription.Size = GLKVector2Make(0, 0);
        m_textureDescription.OriginalSize = GLKVector2Make(0, 0);
    }
}

- (GLenum) getCompressionFormat
{
    GLenum glFormat = 0;
    
    switch (m_textureDescription.Format)
    {
        case DS_TEXTURE_FORMAT_PVRTC_RGB2:
            glFormat = GL_COMPRESSED_RGB_PVRTC_2BPPV1_IMG;
            break;
        case DS_TEXTURE_FORMAT_PVRTC_RGBA2:
            glFormat = GL_COMPRESSED_RGBA_PVRTC_2BPPV1_IMG;
            break;
        case DS_TEXTURE_FORMAT_PVRTC_RGB4:
            glFormat = GL_COMPRESSED_RGB_PVRTC_4BPPV1_IMG;
            break;
        case DS_TEXTURE_FORMAT_PVRTC_RGBA4:
            glFormat = GL_COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;
            break;
        default:
            break;
    }
    
    return glFormat;
}

- (GLint) getBitsPerPixel
{
    GLenum bitsPerPixel = 0;
    
    switch (m_textureDescription.Format)
    {
        case DS_TEXTURE_FORMAT_PVRTC_RGB2:
            bitsPerPixel = 2;
            break;
        case DS_TEXTURE_FORMAT_PVRTC_RGBA2:
            bitsPerPixel = 2;
            break;
        case DS_TEXTURE_FORMAT_PVRTC_RGB4:
            bitsPerPixel = 4;
            break;
        case DS_TEXTURE_FORMAT_PVRTC_RGBA4:
            bitsPerPixel = 4;
            break;
        default:
            break;
    }
    
    return bitsPerPixel;
}

- (unsigned int) NextPot:(unsigned int )n
{
    @synchronized(self)
    {
        n--;
        n |= n >> 1; n |= n >> 2;
        n |= n >> 4; n |= n >> 8;
        n |= n >> 16;
        n++;
        return n;
    }
}


#pragma mark -
#pragma mark Singleton Instance Management

static DSResourceManager *instance = nil;

+ (DSResourceManager *) getInstance
{
	@synchronized (self)
    {
		if (instance == nil)
        {
			instance = [[self alloc] init];
		}
	}
	
	return instance;
}

+ (id) allocWithZone:(NSZone *)zone
{
	@synchronized(self)
    {
		if (instance == nil)
        {
			instance = [super allocWithZone:zone];
			return instance;
		}
	}
	return nil;
}

- (id) init
{
	@synchronized(self)
	{
		if ((self = [super init]))
		{
        }
        
        return self;
    }
}

- (id) copyWithZone:(NSZone *)zone
{
	return self;
}

- (id) retain
{
	return self;
}

- (oneway void) release
{
    return;
}

- (id) autorelease
{
	return self;
}

- (NSUInteger) retainCount
{
	return NSUIntegerMax;
}

- (void) reverseImageData;
{
    //...get the size of the bytes array
    GLuint arraySize = [m_imageData length];
    
    //...get image width and height
    GLuint imageWidth = m_textureDescription.Size.x;
    GLuint imageHeight = m_textureDescription.Size.y;
    GLuint bytesPerPixel = m_textureDescription.BytesPerPixel;
    
    //...use this size to create a new array to be filled with reversed data
    GLubyte *reversedBytes = (GLubyte *)malloc(arraySize * sizeof(GLubyte));
    GLubyte *straightBytes = (GLubyte*)[m_imageData bytes];
    
    //...fill the array with reversed data
    //....the data stored in memory is not in the order expected by opengl, we have to reverse the image
    for (int row = 0 ; row < imageHeight; row++)
    {
        memcpy(reversedBytes + (imageHeight - row - 1) * imageWidth * bytesPerPixel,
               straightBytes + row * imageWidth * bytesPerPixel, imageWidth * bytesPerPixel);
    }
    
    //...replace bytes in the NSData object woth reversed ones
    NSRange bytesRange;
    bytesRange.location = 0;
    bytesRange.length = arraySize;
    [m_imageData replaceBytesInRange:bytesRange withBytes:(void*)reversedBytes];
    free(reversedBytes);
    
    return;
}
@end
