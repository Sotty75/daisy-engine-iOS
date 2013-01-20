//
//  DSTexture.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSObject.h"
#import "DSResourceManager.h"

typedef enum tag_DS_TEXTURE_FILTER
{
    DS_TF_NEAREST,
    DS_TF_LINEAR,
    DS_TF_QUANTITY
}
DS_TEXTURE_FILTER;

typedef enum tag_DS_TEXTURE_MIPMAP_MODE
{
    DS_TMM_NEAREST,
    DS_TMM_LINEAR,
    DS_TMM_NEAREST_NEAREST,    
    DS_TMM_NEAREST_LINEAR,
    DS_TMM_LINEAR_NEAREST,
    DS_TMM_LINEAR_LINEAR,
    DS_TMIP_QUANTITY
}
DS_TEXTURE_MIPMAP_MODE;

typedef enum tag_DS_TEXTURE_COORD_MODE
{
    DS_TCM_CLAMP,
    DS_TCM_REPEAT,
    DS_TCM_MIRRORED_REPEAT,
    DS_TCM_CLAMP_EDGE,
    DS_TCM_QUANTITY
}
DS_TEXTURE_COORD_MODE;

typedef enum tag_DS_TEXTURE_GEN_MODE
{
    DS_TGM_NONE,
    DS_TGM_ENVIRONMENT_MAP,
    DS_TGM_PROJECTED_TEXTURE,
    DS_TGM_QUANTITY
}
DS_TEXTURE_GEN_MODE;

typedef enum tag_DS_TEXTURE_APPLY_MODE
{
    DS_TAM_REPLACE,
    DS_TAM_DECAL,
    DS_TAM_MODULATE,
    DS_TAM_BLEND,
    DS_TAM_ADD,
    DS_TAM_COMBINE,
    DS_TAM_QUANTUTY
}
DS_TEXTURE_APPLY_MODE;

typedef enum tag_DS_TEXTURE_APPLY_COMBINE_FUNC
{   
    DS_TACF_REPLACE,
    DS_TACF_MODULATE,
    DS_TACF_ADD,
    DS_TACF_ADD_SIGNED,
    DS_TACF_SUBTRACT,
    DS_TACF_INTERPOLATE,
    DS_TACF_DOT3_RGB,
    DS_TACF_DOT3_RGBA,
    DS_TACF_QUANTITY
}
DS_TEXTURE_APPLY_COMBINE_FUNC;

typedef enum tag_DS_TEXTURE_APPLY_COMBINE_SRC 
{
    DS_TACS_TEXTURE,
    DS_TACS_PRIMARY_COLOR,
    DS_TACS_CONSTANT,
    DS_TACS_PREVIOUS,
    DS_TACS_QUANTITY
}
DS_TEXTURE_APPLY_COMBINE_SRC;

typedef enum tag_DS_TEXTURE_APPLY_COMBINE_OPERAND 
{
    DS_TACO_SRC_COLOR,
    DS_TACO_ONE_MINUS_SRC_COLOR,
    DS_TACO_SRC_ALPHA,
    DS_TACO_ONE_MINUS_SRC_ALPHA,
    DS_TACO_QUANTITY
}
DS_TEXTURE_APPLY_COMBINE_OPERAND;

typedef enum tag_DS_TEXTURE_APPLY_COMBINE_SCALE 
{
    DS_TACSC_ONE,
    DS_TACSC_TWO,
    DS_TACSC_FOUR,
    DS_TACSC_QUANTITY
}
DS_TEXTURE_APPLY_COMBINE_SCALE;

typedef enum tag_DS_TEXTURE_FILE_FORMAT
{
    DS_FORMAT_UNKNOWN,
    DS_FORMAT_PNG,
    DS_FORMAT_PVR,
    DS_FORMAT_QUANTITY
}
DS_TEXTURE_FILE_FORMAT;


@interface DSTexture : DSObject
{
    
@public
    GLubyte *m_textureData;
    GLuint m_textureWidth;
    GLuint m_textureHeight;
    GLuint m_textureBufferName;
    NSString *m_textureFileName;
    
@private
    DSResourceManager *m_resourceManager;
    DS_TEXTURE_FILTER m_filter;
    DS_TEXTURE_MIPMAP_MODE m_mipmap;
    DS_TEXTURE_COORD_MODE m_coordU;
    DS_TEXTURE_COORD_MODE m_coordV;
    DS_TEXTURE_GEN_MODE m_texGeneration;
    DS_TEXTURE_APPLY_MODE m_apply;
    DS_TEXTURE_APPLY_COMBINE_FUNC m_combineFuncRGB;
    DS_TEXTURE_APPLY_COMBINE_FUNC m_combineFuncAlpha;
    DS_TEXTURE_APPLY_COMBINE_SRC m_combineSrc0_RGB;
    DS_TEXTURE_APPLY_COMBINE_SRC m_combineSrc1_RGB;
    DS_TEXTURE_APPLY_COMBINE_SRC m_combineSrc2_RGB;
    DS_TEXTURE_APPLY_COMBINE_SRC m_combineSrc0_ALPHA;
    DS_TEXTURE_APPLY_COMBINE_SRC m_combineSrc1_ALPHA;
    DS_TEXTURE_APPLY_COMBINE_SRC m_combineSrc2_ALPHA;
    DS_TEXTURE_APPLY_COMBINE_OPERAND m_combineOp0_RGB;
    DS_TEXTURE_APPLY_COMBINE_OPERAND m_combineOp1_RGB;
    DS_TEXTURE_APPLY_COMBINE_OPERAND m_combineOp2_RGB;
    DS_TEXTURE_APPLY_COMBINE_OPERAND m_combineOp0_ALPHA;
    DS_TEXTURE_APPLY_COMBINE_OPERAND m_combineOp1_ALPHA;
    DS_TEXTURE_APPLY_COMBINE_OPERAND m_combineOp2_ALPHA;
    DS_TEXTURE_APPLY_COMBINE_SCALE m_combineScale_RGB;
    DS_TEXTURE_APPLY_COMBINE_SCALE m_combineScale_ALPHA;
    GLKVector4 m_blendColor;
    GLboolean m_isTextureBuffered;
    GLboolean m_isTextureCompressed;
    GLenum m_textureCompressionFormat;
    GLint m_bitsPerPixel;
}

@property (nonatomic, readwrite) DS_TEXTURE_FILTER Filter;
@property (nonatomic, readwrite) DS_TEXTURE_MIPMAP_MODE Mipmap;
@property (nonatomic, readwrite) DS_TEXTURE_COORD_MODE CoordU;
@property (nonatomic, readwrite) DS_TEXTURE_COORD_MODE CoordV;
@property (nonatomic, readwrite) DS_TEXTURE_GEN_MODE TexGeneration;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_MODE Apply;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_FUNC CombineFuncRGB;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_FUNC CombineFuncAlpha;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_SRC CombineSrc0_RGB;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_SRC CombineSrc1_RGB;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_SRC CombineSrc2_RGB;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_SRC CombineSrc0_ALPHA;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_SRC CombineSrc1_ALPHA;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_SRC CombineSrc2_ALPHA;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_OPERAND CombineOp0_RGB;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_OPERAND CombineOp1_RGB;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_OPERAND CombineOp2_RGB;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_OPERAND CombineOp0_ALPHA;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_OPERAND CombineOp1_ALPHA;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_OPERAND CombineOp2_ALPHA;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_SCALE CombineScale_RGB;
@property (nonatomic, readwrite) DS_TEXTURE_APPLY_COMBINE_SCALE CombineScale_ALPHA;
@property (nonatomic, readwrite) GLKVector4 BlendColor;
@property (nonatomic, readwrite) GLboolean IsTextureBuffered;
@property (nonatomic, readwrite) GLboolean IsTextureCompressed;
@property (nonatomic, readwrite) GLenum CompressionFormat;
@property (nonatomic, readwrite) GLint BitsPerPixel;
@property (nonatomic, readwrite) GLuint Width;
@property (nonatomic, readwrite) GLuint Height;

- (id) initWithImage:(NSString*)fileName usingFormat:(DS_TEXTURE_FILE_FORMAT)fileFormat;

@end
