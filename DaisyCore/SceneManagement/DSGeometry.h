//
//  DSGeometry_New.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSSpatial.h"
#import "DSTypes.h"
#import "DSGlobalState.h"
#import "DSBoundingVolume.h"
#import "DSMeshSurface.h"
#import "DSTextureEffect.h"

typedef struct tag_DS_GEOMETRY_OFFSETS
{
    GLuint VertexOffset;
    GLuint NormalOffset;
    GLuint ColorOffset;
    GLuint *TangentOffset;
    GLuint *TextureOffset;
    
} DSGeometryOffsets;

@interface DSGeometry : DSSpatial
{
    // Geometry Type and Format Definitions
    DSGeometryType m_geometryType;
    DSGeometryFormat m_geometryFormat;
     
    // Geometry array size and elements count
    //...local arrays used for normals update logic
    GLuint m_interleavedArraySizeInFloats;
    GLuint m_vertexCount;
    GLuint m_indexesCount;
    GLuint m_stride;
    GLuint m_vertexSize;
    DSGeometryOffsets m_offsets;
    
    // Model Bound
    DSSphereBoundingVolume* m_modelBound;

    // Global State
    NSMutableArray* m_states;
    NSMutableArray* m_lights;
    
    // VBO Data
    GLboolean m_isGeometryCached;
    GLboolean m_isCachingStatic;
    
    // VBA Data
    NSMutableDictionary *m_vertexArrayObjects;

// Geometry Information for Mesh Rendering,
// data is interleaved (vertices, normals and texture) depending on the geometry format
// Format depends on the Geometry Format value
@public
    GLuint *m_indexesArray;
    GLfloat *m_interleavedArray;
    GLuint m_interleavedArrayVBO;
    GLuint m_indexesArrayVBO;
    GLuint m_vertexArrayObject;

}

@property (nonatomic, strong) DSSphereBoundingVolume* ModelBound;
@property (nonatomic, strong) NSMutableArray* States;
@property (nonatomic, strong) NSMutableArray* Lights;
@property (nonatomic, strong) NSMutableDictionary* VAOs;
@property (nonatomic, readwrite) DSGeometryType GeometryType;
@property (nonatomic, readwrite) DSGeometryFormat GeometryFormat;
@property (nonatomic, readwrite) DSGeometryOffsets Offsets;
@property (nonatomic, readwrite) GLuint VertexCount;
@property (nonatomic, readwrite) GLuint IndexesCount;
@property (nonatomic, readwrite) GLfloat* InterleavedArray;
@property (nonatomic, readwrite) GLuint* IndexesArray;
@property (nonatomic, readwrite) GLuint InterleavedArraySizeInFloats;
@property (nonatomic, readwrite) GLuint Stride;
@property (nonatomic, readwrite) GLboolean IsCachingStatic;
@property (nonatomic, readwrite) GLboolean IsGeometryCached;
@property (nonatomic, readwrite) GLuint InterleavedArrayVBO;
@property (nonatomic, readwrite) GLuint IndexesArrayVBO;


// Initialization methods
- (void) initializeGeometryState;

// Model State Update
- (void) updateMS;
- (void) updateModelBound;
- (void) updateModelNormals;
- (void) updateWorldBound;

// Model Texture Update from Effect
- (void) updateModelColors;
- (void) updateModelTextures;
- (void) updateModelTangentsForUnit:(GLuint)textureUnit;

// Render State Update
- (void) applyRenderState:(NSMutableArray *)globalStateStack andLightStack:(DSStack *)lightStack;

// Draw Scene Methods
- (void) drawWithRenderer:(DSRenderer*)renderer noCullEnabled:(BOOL)noCull;
- (void) cacheWithRenderer:(DSRenderer *)renderer;

// Helpers
- (void) calculateOffsetsAndStrideByFormat:(DSGeometryFormat)format;
- (BOOL) hasUVsForUnit:(GLint)texUnit;

@end
