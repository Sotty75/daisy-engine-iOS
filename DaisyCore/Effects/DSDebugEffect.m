//
//  DSDebugEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/17/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSDebugEffect.h"

@implementation DSDebugEffect

@synthesize NormalsDebugArraySizeInFloats = m_normalsDebugArraySizeInFloats;
@synthesize TangentsDebugArraySizeInFloats = m_tangentsDebugArraySizeInFloats;
@synthesize UniformColorShader = m_uniformColorShader;

#pragma mark -
#pragma mark Initialization/Release Methods
- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_DEBUG;
        m_drawEffectSelector = @selector(drawDebugInfo);
        
        //...initialize to 0/NULL array info
        m_normalsDebugArraySizeInFloats = 0;
        m_tangentsDebugArraySizeInFloats = 0;
        m_normalsDebugArray = NULL;
        m_tangentsDebugArray = NULL;
        

    }
    
    return self;
}

- (void) dealloc
{
    if (m_normalsDebugArray != NULL)
        free(m_normalsDebugArray);
    
    if (m_tangentsDebugArray != NULL)
        free(m_tangentsDebugArray);
    
    [super dealloc];
}


#pragma mark -
#pragma mark Generic Class Methods
- (void) updateFromSpatial:(DSSpatial *)entity
{
    // cast spatial to geometry object only if DSTriMesh
    if (![entity isKindOfClass:[DSTriMesh class]])
        return;
    
    DSTriMesh *geometry = (DSTriMesh*)entity;
    
    GLuint stride = 0;
    if (geometry.GeometryFormat == DS_GEOMETRYFORMAT_V3)
    {
        return;
    }
    else
    {
        switch (geometry.GeometryFormat)
        {
            case DS_GEOMETRYFORMAT_V3_N3:
                stride = 6;
                break;
            case DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X1:
                stride = 8;
            default:
                stride = 0;
                break;
        }
    }
    
    m_normalsDebugArraySizeInFloats = geometry.VertexCount * 6;
    m_tangentsDebugArraySizeInFloats = geometry.VertexCount * 6;
    
    GLfloat  *sourceArray = geometry->m_interleavedArray;
    m_normalsDebugArray = malloc(m_normalsDebugArraySizeInFloats * sizeof(GLfloat));
    m_tangentsDebugArray = malloc(m_tangentsDebugArraySizeInFloats * sizeof(GLfloat));
    
    // for each vertex, add the corresponding vector (and vector + normal) to the array
    for (int currentElement = 0; currentElement < geometry.VertexCount; currentElement++)
    {
        m_normalsDebugArray[6*currentElement + 0] = sourceArray[stride*currentElement + 0];
        m_normalsDebugArray[6*currentElement + 1] = sourceArray[stride*currentElement + 1];
        m_normalsDebugArray[6*currentElement + 2] = sourceArray[stride*currentElement + 2];
        m_normalsDebugArray[6*currentElement + 3] = sourceArray[stride*currentElement + 0] + sourceArray[stride*currentElement+3];
        m_normalsDebugArray[6*currentElement + 4] = sourceArray[stride*currentElement + 1] + sourceArray[stride*currentElement+4];
        m_normalsDebugArray[6*currentElement + 5] = sourceArray[stride*currentElement + 2] + sourceArray[stride*currentElement+5];
    }
    
    int j= 0;
    for (int currentElement = 0; currentElement < geometry.VertexCount; currentElement++)
    {
        NSLog(@"Vertex %d", j++);
        NSLog(@"%f", m_normalsDebugArray[6*currentElement + 0]);
        NSLog(@"%f", m_normalsDebugArray[6*currentElement + 1]);
        NSLog(@"%f", m_normalsDebugArray[6*currentElement + 2]);
        NSLog(@"Vertex %d", j++);
        NSLog(@"%f", m_normalsDebugArray[6*currentElement + 3]);
        NSLog(@"%f", m_normalsDebugArray[6*currentElement + 4]);
        NSLog(@"%f", m_normalsDebugArray[6*currentElement + 5]);
    }
}

- (void) enableUniformColorShader
{
    [m_uniformColorShader enable];
}


- (void) initializeShader
{
    //...initialize the shader program of the effect
    m_shader = [[DSVertexLightingShader alloc] init];
    
    //...initialize the shader program of the effect
    m_uniformColorShader = [[DSUniformColorShader alloc] init];
    
    return;
}


@end
