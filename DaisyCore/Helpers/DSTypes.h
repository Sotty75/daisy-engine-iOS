//
//  DSTypes.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 2/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//


#ifndef OpenGLTest_DSTypes_h
#define OpenGLTest_DSTypes_h

#ifndef PI
    #define PI 3.1415926535898
#endif

#import "DSViewport.h"
#import "DSAnimation.h"

typedef enum tag_DSVertexFlags 
{
    VertexFlagsNormals = 1 << 0,
    VertexFlagsTexCoords = 1 << 1,
}
VertexFlags;

typedef enum tag_DSOpenGLVersion
{
    OpenGLES11,
    OpenGLES20
}
DSOpenGLVersion;

typedef enum tag_DSGeometryType
{
    DS_GEOMETRYTYPE_UNDEFINED,
    DS_GEOMETRYTYPE_POLYPOINT,
    DS_GEOMETRYTYPE_POLYLINE_SEGMENTS,
    DS_GEOMETRYTYPE_POLYLINE_OPEN,
    DS_GEOMETRYTYPE_POLYLINE_CLOSED,
    DS_GEOMETRYTYPE_TRIMESH,
    DS_MAX_QUANTITY
}
DSGeometryType;

typedef enum tag_DSGeometryFormat
{
    DS_GEOMETRYFORMAT_V,
    DS_GEOMETRYFORMAT_VN,
    DS_GEOMETRYFORMAT_VT,
    DS_GEOMETRYFORMAT_VNT,
    DS_GEOMETRYFORMAT_QTY,
    DS_GEOMETRYFORMAT_UNKOWN
}
DSGeometryFormat;


typedef enum tag_DSDeviceOrientation
{
    DeviceOrientationUnknown, 
    DeviceOrientationPortrait, 
    DeviceOrientationPortraitUpsideDown, 
    DeviceOrientationLandscapeLeft, 
    DeviceOrientationLandscapeRight, 
    DeviceOrientationFaceUp, 
    DeviceOrientationFaceDown
}
DSDeviceOrientation;

typedef struct tag_DSUniformHandles
{
    GLuint ModelView;
    GLuint Projection;
    GLuint NormalMatrix;
    GLuint LightPosition;
    GLuint TextureTransform;
}
DSUniformHandles;

typedef struct tag_DSAttributeHandles
{
    GLint Position;
    GLint Normal;
    GLint Ambient;
    GLint Diffuse;
    GLint Specular;
    GLint Shininess;
    GLint TextureCoord;
}
DSAttributeHandles;

typedef enum tag_DSTextureFormat
{
    TextureFormatGray,
    TextureFormatGrayAlpha,
    TextureFormatRGB,
    TextureFormatRGBA,
    TextureFormatPvrtcRgb2,
    TextureFormatPvrtcRgba2,
    TextureFormatPvrtcRgb4,
    TextureFormatPvrtcRgba4,
    TextureFormat565,
    TextureFormat5551,
}
DSTextureFormat;

typedef struct tag_DSTextureDescription
{
    DSTextureFormat Format;
    GLKVector2 Size;
    GLKVector2 OriginalSize;
    GLuint BitsPerComponent;
    GLuint BytesPerPixel;
    GLuint MipCount;
}
DSTextureDescription;

typedef enum tag_DSGlobalStateType
{
    DS_GLOBALSTATE_ALPHA,
    DS_GLOBALSTATE_CULL,
    DS_GLOBALSTATE_FOG,
    DS_GLOBALSTATE_MATERIAL,
    DS_GLOBALSTATE_SHADE,
    DS_GLOBALSTATE_ZBUFFER,
    DS_GLOBALSTATE_MAXSTATE,
    DS_GLOBALSTATE_UNDEFINED,
} 
DSGlobalStateType;
#endif
