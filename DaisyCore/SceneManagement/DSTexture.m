//
//  DSTexture.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSTexture.h"

@implementation DSTexture

@synthesize Filter = m_filter;
@synthesize Mipmap = m_mipmap;
@synthesize CoordU = m_coordU;
@synthesize CoordV = m_coordV;
@synthesize TexGeneration = m_texGeneration;
@synthesize Apply = m_apply;
@synthesize BlendColor = m_blendColor;
@synthesize CombineFuncAlpha = m_combineFuncAlpha;
@synthesize CombineFuncRGB = m_combineFuncRGB;
@synthesize CombineSrc0_RGB = m_combineSrc0_RGB;
@synthesize CombineSrc1_RGB = m_combineSrc1_RGB;
@synthesize CombineSrc2_RGB = m_combineSrc2_RGB;
@synthesize CombineSrc0_ALPHA = m_combineSrc0_ALPHA;
@synthesize CombineSrc1_ALPHA = m_combineSrc1_ALPHA;
@synthesize CombineSrc2_ALPHA = m_combineSrc2_ALPHA;
@synthesize CombineOp0_RGB = m_combineOp0_RGB;
@synthesize CombineOp1_RGB = m_combineOp1_RGB;
@synthesize CombineOp2_RGB = m_combineOp2_RGB;
@synthesize CombineOp0_ALPHA = m_combineOp0_ALPHA;
@synthesize CombineOp1_ALPHA = m_combineOp1_ALPHA;
@synthesize CombineOp2_ALPHA = m_combineOp2_ALPHA;
@synthesize CombineScale_RGB = m_combineScale_RGB;
@synthesize CombineScale_ALPHA = m_combineScale_ALPHA;
@synthesize IsTextureBuffered = m_isTextureBuffered;
@synthesize IsTextureCompressed = m_isTextureCompressed;
@synthesize CompressionFormat = m_textureCompressionFormat;
@synthesize BitsPerPixel = m_bitsPerPixel;
@synthesize Width = m_textureWidth;
@synthesize Height = m_textureHeight;

- (id) init
{
    if (self = [super init]) 
    {
        m_resourceManager = [DSResourceManager getInstance];
        
        self.Filter = DS_TF_LINEAR;
        self.Mipmap = DS_TMM_LINEAR_LINEAR;
        self.CoordU = DS_TCM_CLAMP_EDGE;
        self.CoordV = DS_TCM_CLAMP_EDGE;
        self.TexGeneration = DS_TGM_NONE;
        self.Apply = DS_TAM_REPLACE;
        self.BlendColor = GLKVector4Make(0, 0, 0, 1);
        self.CombineFuncAlpha = DS_TACF_REPLACE;
        self.CombineFuncRGB  = DS_TACF_REPLACE;
        self.CombineSrc0_RGB = DS_TACS_TEXTURE;
        self.CombineSrc1_RGB = DS_TACS_TEXTURE;
        self.CombineSrc2_RGB = DS_TACS_TEXTURE;
        self.CombineSrc0_ALPHA = DS_TACS_TEXTURE;
        self.CombineSrc1_ALPHA = DS_TACS_TEXTURE;
        self.CombineSrc2_ALPHA = DS_TACS_TEXTURE;
        self.CombineOp0_RGB = DS_TACO_SRC_COLOR;
        self.CombineOp1_RGB = DS_TACO_SRC_COLOR;
        self.CombineOp2_RGB = DS_TACO_SRC_COLOR;
        self.CombineOp0_ALPHA = DS_TACO_SRC_COLOR;
        self.CombineOp1_ALPHA = DS_TACO_SRC_COLOR;
        self.CombineOp2_ALPHA = DS_TACO_SRC_COLOR;
        self.CombineScale_RGB = DS_TACSC_ONE;
        self.CombineScale_ALPHA = DS_TACSC_ONE;
        self.IsTextureBuffered = NO;
        self.IsTextureCompressed = NO;
        self.BitsPerPixel = 0;
        
        m_textureData = NULL;
        m_textureWidth = 0;
        m_textureHeight = 0;
        m_textureBufferName = 0;
    }
    
    return self;
}

// Supported texture file formats are PNG and PRV
- (id) initWithImage:(NSString*)fileName usingFormat:(DS_TEXTURE_FILE_FORMAT)fileFormat
{
    if (self = [super init])
    {
        m_resourceManager = [DSResourceManager getInstance];
        
        self.Filter = DS_TF_LINEAR;
        self.Mipmap = DS_TMM_LINEAR_LINEAR;
        self.CoordU = DS_TCM_REPEAT;
        self.CoordV = DS_TCM_REPEAT;
        self.TexGeneration = DS_TGM_NONE;
        self.Apply = DS_TAM_REPLACE;
        self.BlendColor = GLKVector4Make(0, 0, 0, 1);        
        self.CombineFuncAlpha = DS_TACF_REPLACE;
        self.CombineFuncRGB  = DS_TACF_REPLACE;
        self.CombineSrc0_RGB = DS_TACS_TEXTURE;
        self.CombineSrc1_RGB = DS_TACS_TEXTURE;
        self.CombineSrc2_RGB = DS_TACS_TEXTURE;
        self.CombineSrc0_ALPHA = DS_TACS_TEXTURE;
        self.CombineSrc1_ALPHA = DS_TACS_TEXTURE;
        self.CombineSrc2_ALPHA = DS_TACS_TEXTURE;
        self.CombineOp0_RGB = DS_TACO_SRC_COLOR;
        self.CombineOp1_RGB = DS_TACO_SRC_COLOR;
        self.CombineOp2_RGB = DS_TACO_SRC_COLOR;
        self.CombineOp0_ALPHA = DS_TACO_SRC_COLOR;
        self.CombineOp1_ALPHA = DS_TACO_SRC_COLOR;
        self.CombineOp2_ALPHA = DS_TACO_SRC_COLOR;
        self.CombineScale_RGB = DS_TACSC_ONE;
        self.CombineScale_ALPHA = DS_TACSC_ONE;
        self.IsTextureBuffered = NO;
        self.BitsPerPixel = 0;
        
        switch (fileFormat)
        {
            m_textureFileName = fileName;
            
            case DS_FORMAT_PNG:
                [m_resourceManager loadPngImage:fileName];
                [m_resourceManager getImageData:(&m_textureData)];
                m_textureWidth = (GLuint)[m_resourceManager getImageSize].x;
                m_textureHeight = (GLuint)[m_resourceManager getImageSize].y;
                m_bitsPerPixel = [m_resourceManager getBitsPerPixel];
                [m_resourceManager unloadImage];
                m_isTextureCompressed = NO;
                break;
            case DS_FORMAT_PVR:
                [m_resourceManager loadPvrImage:fileName];
                [m_resourceManager getImageData:(&m_textureData)];
                m_textureWidth = (GLuint)[m_resourceManager getImageSize].x;
                m_textureHeight = (GLuint)[m_resourceManager getImageSize].y;
                m_bitsPerPixel = [m_resourceManager getBitsPerPixel];
                m_textureCompressionFormat = [m_resourceManager getCompressionFormat];
                m_isTextureCompressed = YES;
                [m_resourceManager unloadImage];
                break;
            default:
                m_textureData = NULL;
                m_textureWidth = 0;
                m_textureHeight = 0;
                break;
        }
        
        m_textureBufferName = 0;
    }
    
    return self;
}

-(void) dealloc
{
    if (m_textureData != NULL)
        free(m_textureData);
    
    [super dealloc];
}

@end
