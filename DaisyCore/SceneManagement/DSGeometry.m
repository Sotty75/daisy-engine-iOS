//
//  DSGeometry_New.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGeometry.h"

@implementation DSGeometry

@synthesize ModelBound = m_modelBound;
@synthesize States = m_states;
@synthesize Lights = m_lights;
@synthesize GeometryType = m_geometryType;
@synthesize GeometryFormat = m_geometryFormat;
@synthesize IndexesArray = m_indexesArray;
@synthesize IndexesCount = m_indexesCount;
@synthesize InterleavedArray = m_interleavedArray;
@synthesize InterleavedArraySizeInFloats = m_interleavedArraySizeInFloats;
@synthesize VertexCount = m_vertexCount;
@synthesize Stride = m_stride;
@synthesize Offsets = m_offsets;
@synthesize IsCachingStatic = m_isCachingStatic;
@synthesize IsGeometryCached = m_isGeometryCached;
@synthesize InterleavedArrayVBO = m_interleavedArrayVBO;
@synthesize IndexesArrayVBO = m_indexesArrayVBO;
@synthesize VAOs = m_vertexArrayObjects;

#pragma mark -
#pragma mark Initialization Methods

- (void) initializeGeometryState
{
    //...initialize model level render states array, using during the draw method
    self.States = [[NSMutableArray alloc] initWithCapacity:DS_GLOBALSTATE_MAXSTATE];
    for (int i = 0; i < DS_GLOBALSTATE_MAXSTATE; ++i)
        [self.States addObject:[[DSGlobalState alloc] init]];
    
    //...initialize the lights attached to this node
    self.Lights = [[NSMutableArray alloc] init];
    
    //...initialize the VAOs mutable array
    self.VAOs = [[NSMutableDictionary alloc] init];
    
    self.ModelBound = [[DSSphereBoundingVolume alloc] initWithCenter:GLKVector3Make(0, 0, 0) andRadius:1];
    
    if (self.InterleavedArray != NULL)
        [self.ModelBound computeFromGeometry:self];
    
    //...initialize GPU cache data
    self.IsCachingStatic = NO;
    self.IsGeometryCached = NO;
    self.IndexesArrayVBO = 0;
    self.InterleavedArrayVBO = 0;
}

- (void) dealloc
{
    if (m_effect != nil && [m_effect.Textures count] > 0)
    {
        free(m_offsets.TextureOffset);
        free(m_offsets.TangentOffset);
    }
    
    if (m_indexesArray != NULL)
        free(m_indexesArray);
    
    if (m_interleavedArray != NULL)
        free(m_interleavedArray);

    
}

#pragma mark -
#pragma mark Geometry Updates Methods

- (void) updateMS
{
    [self updateModelBound];
    [self updateModelNormals];
}

// Computes a model bounding volume from
// a collection of vertices using the compute from data method
- (void) updateModelBound
{
    if (self.InterleavedArray != NULL)
        [self.ModelBound computeFromGeometry:self];
    
    return;
}

// Update the model normals, the actual implementation is responsibility of
// the derived classes (for example trimesh)
- (void) updateModelNormals
{
    return;
}

// Update the model tangents, the actual implementation is responsibility of
// the derived classes (for example trimesh)
- (void) updateModelTangentsForUnit:(GLuint)textureUnit
{
    return;
}

#pragma mark -
#pragma mark Spatial Methods
// Update the world bound from the model bound applying the current world transoform
- (void) updateWorldBound
{
    m_WorldBound = (DSSphereBoundingVolume*)[self.ModelBound transformBy:self.WorldTransform];
    return;
}

#pragma mark - 
#pragma mark Draw Scene Methods
- (void) drawWithRenderer:(DSRenderer*)renderer noCullEnabled:(BOOL)noCull
{
    [renderer drawGeometry:self];
    
    return;
}

#pragma mark -
#pragma mark Cache Scene Methods
- (void) cacheWithRenderer:(DSRenderer*)renderer
{
    // At geometry level, we are going to cache
    // the VAOs for any local effect
    if (self.Effect != nil)
        [renderer cacheEffect:self.Effect];
    
    [renderer cacheGeometry:self];
    
    // Remove Local Effect from effects cache,
    // in order to repeat the process for other leaf nodes
    if (self.Effect != nil)
        [renderer removeEffectFromCache];
    return;
}


#pragma mark -
#pragma mark Render State Update Methods
- (void) applyRenderState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack
{
    //...update the geometry state
    for (int i = 0; i < DS_GLOBALSTATE_MAXSTATE; ++i)
    {
        //...state
        DSGlobalState *currentState = [[globalStateStack objectAtIndex:i] getTop];
        DSGlobalState *previousState = [m_states objectAtIndex:currentState.getGlobalStateType];
        [m_states replaceObjectAtIndex:currentState.getGlobalStateType withObject:currentState];
        
        // release previous state
        previousState = nil;
    }
    
    //...clear previous light status
    [m_lights removeAllObjects];
    
    //...regenerate lights]
    for (DSLight *currentLight in lightStack.Data)
    {
        [m_lights addObject:currentLight];
    }

    return;
}

#pragma mark - 
#pragma mark Helper Methods
- (void) calculateOffsetsAndStrideByFormat:(DSGeometryFormat)format
{
    m_stride = 0;
    m_offsets.VertexOffset = 0;
    m_offsets.NormalOffset = 0;
    m_offsets.ColorOffset = 0;
    m_offsets.TangentOffset = NULL;
    m_offsets.TextureOffset = NULL;
    
    GLuint floatsPerElement = 0;
    GLuint textureUnits = 0;

    switch (format)
    {
        case DS_GEOMETRYFORMAT_V3:
            break;
        case DS_GEOMETRYFORMAT_V3_N3:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            floatsPerElement = 6;
            break;
        case DS_GEOMETRYFORMAT_V3_N3_RGB3:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            m_offsets.ColorOffset = 6 * sizeof(GLfloat);
            floatsPerElement = 9;
            break;
        case DS_GEOMETRYFORMAT_V3_N3_RGBA4:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            m_offsets.ColorOffset = 6 * sizeof(GLfloat);
            floatsPerElement = 10;
            break;
        case DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X1:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            textureUnits = 1;
            floatsPerElement = 6 + textureUnits * 6;
            break;
        case DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X2:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            textureUnits = 2;
            floatsPerElement = 6 + textureUnits * 6;
            break;
        case DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X3:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            textureUnits = 3;
            floatsPerElement = 6 + textureUnits * 6;
            break;
        case DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X4:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            textureUnits = 4;
            floatsPerElement = 6 + textureUnits * 6;
            break;
        case DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X5:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            textureUnits = 5;
            floatsPerElement = 6 + textureUnits * 6;
            break;
        case DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X6:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            textureUnits = 6;
            floatsPerElement = 6 + textureUnits * 6;
            break;
        case DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X7:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            textureUnits = 7;
            floatsPerElement = 6 + textureUnits * 6;
            break;
        case DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X8:
            m_offsets.NormalOffset = 3 * sizeof(GLfloat);
            textureUnits = 8;
            floatsPerElement = 6 + textureUnits * 6;
            break;
        default:
            break;
    }
    
    if (textureUnits > 0)
    {
        m_offsets.TangentOffset = malloc(textureUnits * sizeof(GLfloat));
        m_offsets.TextureOffset = malloc(textureUnits * sizeof(GLfloat));
        
        for (GLuint i = 0; i < textureUnits; ++i)
        {
            m_offsets.TangentOffset[i] = (6 + 6 * i) * sizeof(GLfloat);
            m_offsets.TextureOffset[i] = (10 + 6 * i) * sizeof(GLfloat);
        }
    }
    
    m_vertexSize = floatsPerElement;
    m_stride = floatsPerElement * sizeof(GLfloat);
    
    return;
}

- (BOOL) hasUVsForUnit:(GLint)texUnit
{
    if (self.GeometryFormat < DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X1)
        return NO;
    
    GLint texUnitsWithUVs = self.GeometryFormat - DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X1;
    
    if (texUnit <= texUnitsWithUVs)
        return YES;
    
    return NO;
}

// For the DSGeometry class, when the effect is set the system
// loads in the interleaved array the color/texture info
- (void) replaceEffectWith:(DSEffect *)Effect
{
    [super replaceEffectWith:Effect];
    
    if ([m_effect.Textures count] > 0)
    {
        [self updateModelTextures];
    }
    else if (m_effect->m_colorRGBs != NULL || m_effect->m_colorRGBAs != NULL)
    {
        [self updateModelColors];
    }
    
    return;
}

- (void) updateModelColors
{
    if (m_effect == nil)
    {
        return;
    }
    
    // This value is necessary to copy correct data from old array
    GLint oldFloats = m_stride / sizeof(GLfloat);
    GLfloat *sourceArray = NULL;

    // It is not granted we have normals in the array
    BOOL hasNormals = NO;
    m_geometryFormat == DS_GEOMETRYFORMAT_V3 ? (hasNormals = NO) : (hasNormals = YES);
    
    // Update the stride and offsets to use the new geometry format
    
    if ((m_effect->m_colorRGBAs) != NULL)
    {
        m_geometryFormat = DS_GEOMETRYFORMAT_V3_N3_RGBA4;
        sourceArray = m_effect->m_colorRGBAs;
    }
    else
    {
        m_geometryFormat = DS_GEOMETRYFORMAT_V3_N3_RGB3;
        sourceArray = m_effect->m_colorRGBs;
    }
    
    [self calculateOffsetsAndStrideByFormat:m_geometryFormat];
    m_interleavedArraySizeInFloats = (m_stride / sizeof(GLfloat)) * m_vertexCount;
    
    // A new array is allocated which will contain the updated vertex attributes
    GLfloat *updatedArray = (GLfloat *)malloc(m_stride * m_vertexCount);
    
    // New array floats per element
    GLint newFloats = m_stride / sizeof(GLfloat);
    
    // Copy data from effect into the interleaved array
    for (int currentVertex = 0; currentVertex < m_vertexCount; currentVertex++)
    {
        // Copy vertex coordinates
        updatedArray[newFloats * currentVertex + 0] = m_interleavedArray[oldFloats * currentVertex + 0];
        updatedArray[newFloats * currentVertex + 1] = m_interleavedArray[oldFloats * currentVertex + 1];
        updatedArray[newFloats * currentVertex + 2] = m_interleavedArray[oldFloats * currentVertex + 2];
        
        // Copy normals coordinates (if present)
        if (hasNormals)
        {
            updatedArray[newFloats * currentVertex + 3] = m_interleavedArray[oldFloats * currentVertex + 3];
            updatedArray[newFloats * currentVertex + 4] = m_interleavedArray[oldFloats * currentVertex + 4];
            updatedArray[newFloats * currentVertex + 5] = m_interleavedArray[oldFloats * currentVertex + 5];
        }
        else
        {
            updatedArray[newFloats * currentVertex + 3] = 0;
            updatedArray[newFloats * currentVertex + 4] = 0;
            updatedArray[newFloats * currentVertex + 5] = 0;
        }
        
        if (m_geometryFormat == DS_GEOMETRYFORMAT_V3_N3_RGBA4)
        {
            // Copy vertex coordinates
            updatedArray[newFloats * currentVertex + 6] = sourceArray[4 * currentVertex + 0];
            updatedArray[newFloats * currentVertex + 7] = sourceArray[4 * currentVertex + 1];
            updatedArray[newFloats * currentVertex + 8] = sourceArray[4 * currentVertex + 2];
            updatedArray[newFloats * currentVertex + 9] = sourceArray[4 * currentVertex + 3];
        }
        else
        {
            updatedArray[newFloats * currentVertex + 6] = sourceArray[4 * currentVertex + 0];
            updatedArray[newFloats * currentVertex + 7] = sourceArray[4 * currentVertex + 1];
            updatedArray[newFloats * currentVertex + 8] = sourceArray[4 * currentVertex + 2];
        }
    }
    
    // Discard the old array and use the new updated one
    free(m_interleavedArray);
    m_interleavedArray = updatedArray;
    
    // If we had no normals specified
    // we calculate them on the fly
    if (!hasNormals)
        [self updateModelNormals];

    return;
}


- (void) updateModelTextures
{
    if (m_effect == nil)
    {
        return;
    }
    
    // This value is necessary to copy correct data from old array
    GLint oldFloats = m_stride / sizeof(GLfloat);
    
    // It is not granted we have normals in the array
    BOOL hasNormals = NO;
    m_geometryFormat == DS_GEOMETRYFORMAT_V3 ? (hasNormals = NO) : (hasNormals = YES);
    
    // Update the stride and offsets to use the new geometry format
    GLushort activeTextureUnits = [m_effect.Textures count];
    m_geometryFormat = DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X1 + (activeTextureUnits - 1);
    [self calculateOffsetsAndStrideByFormat:m_geometryFormat];
    m_interleavedArraySizeInFloats = (m_stride / sizeof(GLfloat)) * m_vertexCount;
    
    // A new array is allocated which will contain the updated vertex attributes
    GLfloat *updatedArray = (GLfloat *)malloc(m_stride * m_vertexCount);
    
    // New array floats per element
    GLint newFloats = m_stride / sizeof(GLfloat);
    
    // Copy data
    for (int currentVertex = 0; currentVertex < m_vertexCount; currentVertex++)
    {
        // Copy vertex coordinates
        updatedArray[newFloats * currentVertex + 0] = m_interleavedArray[oldFloats * currentVertex + 0];
        updatedArray[newFloats * currentVertex + 1] = m_interleavedArray[oldFloats * currentVertex + 1];
        updatedArray[newFloats * currentVertex + 2] = m_interleavedArray[oldFloats * currentVertex + 2];
        
        // Copy normals coordinates (if present)
        if (hasNormals)
        {
            updatedArray[newFloats * currentVertex + 3] = m_interleavedArray[oldFloats * currentVertex + 3];
            updatedArray[newFloats * currentVertex + 4] = m_interleavedArray[oldFloats * currentVertex + 4];
            updatedArray[newFloats * currentVertex + 5] = m_interleavedArray[oldFloats * currentVertex + 5];
        }
        else
        {
            updatedArray[newFloats * currentVertex + 3] = 0;
            updatedArray[newFloats * currentVertex + 4] = 0;
            updatedArray[newFloats * currentVertex + 5] = 0;
        }
        
        // For each unit reserve tangents memory an copy texture coordinates
        for (int unit = 0; unit < activeTextureUnits; unit++)
        {
            GLuint tangentOffset = m_offsets.TangentOffset[unit] / sizeof(GLfloat);
            GLuint textureOffset = m_offsets.TextureOffset[unit] / sizeof(GLfloat);
            
            // Set the source array pointer to the
            // correct array of texture coordinates
            NSValue *sourcePointerBoxed = [m_effect.TexturesUVs objectAtIndex:unit];
            GLfloat *sourceArray = (GLfloat*)[sourcePointerBoxed pointerValue];
            
            // Reserve memory for the tangent data
            updatedArray[newFloats * currentVertex + tangentOffset + 0] = 0;
            updatedArray[newFloats * currentVertex + tangentOffset + 1] = 0;
            updatedArray[newFloats * currentVertex + tangentOffset + 2] = 0;
            updatedArray[newFloats * currentVertex + tangentOffset + 3] = 0;
            
            // Copy texture coordinates to the interleaved array
            updatedArray[newFloats * currentVertex + textureOffset + 0] = sourceArray[2 * currentVertex + 0];
            updatedArray[newFloats * currentVertex + textureOffset + 1] = sourceArray[2 * currentVertex + 1];
        }
        
    }

    // Discard the old array and use the new updated one
    free(m_interleavedArray);
    m_interleavedArray = updatedArray;
    
    // If we had no normals specified
    // we calculate them on the fly
    if (!hasNormals)
        [self updateModelNormals];
    
    // We can update the model tangents
    for (int unit = 0; unit < activeTextureUnits; unit++)
        [self updateModelTangentsForUnit:(GLuint)unit];

    return;
}


@end
