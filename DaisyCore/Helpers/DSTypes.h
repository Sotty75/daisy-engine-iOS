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
    DS_GEOMETRYTYPE_2D_QUAD,
    DS_GEOMETRYTYPE_2D_SPRITE,
    DS_GEOMETRYTYPE_2D_FONT,
    DS_GEOMETRYTYPE_2D_TEXT,
    DS_MAX_QUANTITY
}
DSGeometryType;

typedef enum tag_DSGeometryFormat
{
    DS_GEOMETRYFORMAT_V3,
    DS_GEOMETRYFORMAT_V3_N3,
    DS_GEOMETRYFORMAT_V3_N3_RGB3,
    DS_GEOMETRYFORMAT_V3_N3_RGBA4,
    DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X1,
    DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X2,
    DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X3,
    DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X4,
    DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X5,
    DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X6,
    DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X7,
    DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X8,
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

typedef enum tag_DSTextureFormat
{
    DS_TEXTURE_FORMAT_GRAY,
    DS_TEXTURE_FORMAT_GRAY_ALPHA,
    DS_TEXTURE_FORMAT_RGB,
    DS_TEXTURE_FORMAT_RGBA,
    DS_TEXTURE_FORMAT_PVRTC_RGB2,
    DS_TEXTURE_FORMAT_PVRTC_RGBA2,
    DS_TEXTURE_FORMAT_PVRTC_RGB4,
    DS_TEXTURE_FORMAT_PVRTC_RGBA4,
    DS_TEXTURE_FORMAT_565,
    DS_TEXTURE_FORMAT_5551,
    DS_TEXTURE_FORMAT_QTY,
    DS_TEXTURE_FORMAT_UNKNOWN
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
