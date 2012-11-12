//
//  DSQuad.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DS2DQuad.h"
#import "DSMaterialState.h"
#import "DSAlphaState.h"
#import "DSZBufferState.h"
#import "DSGlobalSettings.h"

@implementation DS2DQuad

@synthesize Alpha = m_alpha;

#pragma mark -
#pragma mark Initialization Method

// Origin, Width and Height are expressed in (u,v) coordinates
- (id) initWithTexture:(DSTexture*)texture origin:(CGPoint)origin width:(GLfloat)w height:(GLfloat)h
{
    if (self = [super init])
    {
        m_geometryType = DS_GEOMETRYTYPE_2D_QUAD;
        m_geometryFormat = DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X1;
        m_alpha = 1;
        
        m_vertexCount = 4;
        m_indexesCount = 6;
        
        [self calculateOffsetsAndStrideByFormat:m_geometryFormat];
        m_interleavedArraySizeInFloats = (m_stride / sizeof(GLfloat)) * m_vertexCount;
        GLuint floats = m_stride / sizeof(GLfloat);
        
        // Create interleaved and indexes array
        m_interleavedArray = (GLfloat*)malloc(m_interleavedArraySizeInFloats * sizeof(GLfloat));
        m_indexesArray = (GLuint*)malloc(m_indexesCount * sizeof(GLuint));
        GLfloat *textureUVs = (GLfloat*)malloc(m_vertexCount * 2 * sizeof(GLfloat));

        // Fill the indexes array
        m_indexesArray[0] = 0;
        m_indexesArray[1] = 2;
        m_indexesArray[2] = 1;
        m_indexesArray[3] = 0;
        m_indexesArray[4] = 3;
        m_indexesArray[5] = 2;
        
        GLfloat width = 0.5 * texture.Width * w;
        GLfloat height = 0.5 * texture.Height * h;
        
        // Vertex 0 Attributes
        {
            // Fill interleaved array
            m_interleavedArray[floats * 0 + 0] = - width;
            m_interleavedArray[floats * 0 + 1] = - height;
            m_interleavedArray[floats * 0 + 2] = 0;
            
            // Fill normals data
            m_interleavedArray[floats * 0 + 3] = 0;
            m_interleavedArray[floats * 0 + 4] = 0;
            m_interleavedArray[floats * 0 + 5] = 1;
            
            // Fill tangents data
            m_interleavedArray[floats * 0 + 6] = 0;
            m_interleavedArray[floats * 0 + 7] = 1;
            m_interleavedArray[floats * 0 + 8] = 1;
            m_interleavedArray[floats * 0 + 9] = 0;
            
            // Fill textures data
            textureUVs[0] = origin.x;
            textureUVs[1] = origin.y;
        }

        // Vertex 1 Attributes
        {
            // Fill interleaved array
            m_interleavedArray[floats * 1 + 0] = - width;
            m_interleavedArray[floats * 1 + 1] = height;
            m_interleavedArray[floats * 1 + 2] = 0;
            
            // Fill normals data
            m_interleavedArray[floats * 1 + 3] = 0;
            m_interleavedArray[floats * 1 + 4] = 0;
            m_interleavedArray[floats * 1 + 5] = 1;
            
            // Fill tangents data
            m_interleavedArray[floats * 1 + 6] = 0;
            m_interleavedArray[floats * 1 + 7] = 1;
            m_interleavedArray[floats * 1 + 8] = 1;
            m_interleavedArray[floats * 1 + 9] = 0;
            
            // Fill textures data
            textureUVs[2] = origin.x;
            textureUVs[3] = origin.y + h;
        }

        // Vertex 2 Attributes
        {
            // Fill interleaved array
            m_interleavedArray[floats * 2 + 0] = width;
            m_interleavedArray[floats * 2 + 1] = height;
            m_interleavedArray[floats * 2 + 2] = 0;
            
            // Fill normals data
            m_interleavedArray[floats * 2 + 3] = 0;
            m_interleavedArray[floats * 2 + 4] = 0;
            m_interleavedArray[floats * 2 + 5] = 1;
            
            // Fill tangents data
            m_interleavedArray[floats * 2 + 6] = 0;
            m_interleavedArray[floats * 2 + 7] = 1;
            m_interleavedArray[floats * 2 + 8] = 1;
            m_interleavedArray[floats * 2 + 9] = 0;
            
            // Fill textures data
            textureUVs[4] = origin.x + w;
            textureUVs[5] = origin.y + h;
        }

        // Vertex 3 Attributes
        {
            // Fill interleaved array
            m_interleavedArray[floats * 3 + 0] = width;
            m_interleavedArray[floats * 3 + 1] = -height;
            m_interleavedArray[floats * 3 + 2] = 0;
            
            // Fill normals data
            m_interleavedArray[floats * 3 + 3] = 0;
            m_interleavedArray[floats * 3 + 4] = 0;
            m_interleavedArray[floats * 3 + 5] = 1;
            
            // Fill tangents data
            m_interleavedArray[floats * 3 + 6] = 0;
            m_interleavedArray[floats * 3 + 7] = 1;
            m_interleavedArray[floats * 3 + 8] = 1;
            m_interleavedArray[floats * 3 + 9] = 0;
            
            // Fill textures data
            textureUVs[6] = origin.x + w;
            textureUVs[7] = origin.y;
        }
        
        
        
        DSQuadEffect* effect = [[DSQuadEffect alloc] initWithTexture:texture withUVs:textureUVs withArraySize:8];
        [self setEffect:effect];
        [effect release];
        
        [self initializeGeometryState];
        
        DSAlphaState* quadAlpha = [[DSAlphaState alloc] init];
        quadAlpha.Enabled = YES;
        [self setCurrentGlobalState:quadAlpha];
        [quadAlpha release];
        
        [self setPositionCoordX:0 CoordY:0];
    }
    
    return self;
}

- (void) setVertexArrayTop:(GLfloat)top Bottom:(GLfloat)bottom Right:(GLfloat)right Left:(GLfloat)left
{
    GLuint floats = m_stride / sizeof(GLfloat);

    // Vertex 0
    m_interleavedArray[floats * 0 + 0] = left;
    m_interleavedArray[floats * 0 + 1] = bottom;
    m_interleavedArray[floats * 0 + 2] = 0;

    // Vertex 1
    m_interleavedArray[floats * 1 + 0] = left;
    m_interleavedArray[floats * 1 + 1] = top;
    m_interleavedArray[floats * 1 + 2] = 0;
    
    // Vertex 2
    m_interleavedArray[floats * 2 + 0] = right;
    m_interleavedArray[floats * 2 + 1] = top;
    m_interleavedArray[floats * 2 + 2] = 0;

    // Vertex 3
    m_interleavedArray[floats * 3 + 0] = right;
    m_interleavedArray[floats * 3 + 1] = bottom;
    m_interleavedArray[floats * 3 + 2] = 0;

    return;
}

- (void) setPositionCoordX:(GLuint)x CoordY:(GLuint)y
{
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    
    GLint xDelta = - settings.ScreenWidth;
    GLint yDelta = - settings.ScreenHeight;
    
    [self.LocalTransform setTranslate:GLKVector3Make(((GLfloat)xDelta)/2 + x, ((GLfloat)yDelta)/2 + y, 0)];
}

- (void) setScale:(GLfloat)scale
{
    [self.LocalTransform setScale:GLKVector3Make(scale, scale, scale)];
}

- (void) setRotationByAngle:(GLfloat)degrees
{
    GLfloat radians = 2 * PI * (degrees / 360);
    GLKMatrix3 rotation = GLKMatrix3MakeRotation(radians, 0, 0, -1);
    
    [self.LocalTransform setRotate:rotation];
}

- (void) setAlpha:(GLfloat)Alpha
{
    if (Alpha > 1)
        m_alpha = 1;
    else if (Alpha < 0)
        m_alpha = 0;
    else
        m_alpha = Alpha;
    
    return;
}
@end
