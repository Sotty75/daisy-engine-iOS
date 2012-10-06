//
//  DSMesh.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//


#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSSurface.h"
#import "DSTexture.h"

@interface DSMeshSurface : DSSurface
{
    // Arrays size
    GLuint m_indexesArraySize;
    GLuint m_vertexCount;
    GLuint m_vertexArraySize;
    GLuint m_normalsArraySize;
    GLuint m_textureUVArraySize;

    // Texture Info
    BOOL m_isTextured;
    NSString *m_textureName;
    DS_TEXTURE_FILE_FORMAT m_textureFormat;
    
    // Geometry Info
    DSGeometryFormat m_geometryFormat;
    
@public
    GLuint *m_indexesArray;
    GLfloat *m_vertexArray;
    GLfloat *m_normalsArray;
    GLfloat *m_textureUVArray;   // [tu, tv]
}

@property (nonatomic, retain) NSString *TextureName;
@property (nonatomic, readwrite) BOOL IsTextured;
@property (nonatomic, readwrite) DSGeometryFormat GeometryFormat;
@property (nonatomic, readwrite) GLuint VertexCount;
@property (nonatomic, readwrite) GLuint InterleavedArraySize;
@property (nonatomic, readwrite) GLuint TextureUVArraySize;
@property (nonatomic, readwrite) GLuint IndexesArraySize;
@property (nonatomic, readwrite) GLuint *IndexesArray;
@property (nonatomic, readwrite) GLfloat *InterleavedArray;
@property (nonatomic, readwrite) GLfloat *TextureUVArray;
@property (nonatomic, readwrite) DS_TEXTURE_FILE_FORMAT TextureFormat;

//..initialization method
- (id) initWithName:(NSString*) name;

// Mesh Setter / Getter Methods
- (void) setIndexesArrayWithArray:(const GLuint *)inputArray withSize:(const GLuint) arraySize;
- (void) setVertexArrayWithArray:(const GLfloat *)inputArray withSize:(const GLuint) arraySize;
- (void) setNormalArrayWithArray:(const GLfloat *)inputArray withSize:(const GLuint) arraySize;
- (void) setTextureArrayWithArray:(const GLfloat *)inputArray withSize:(const GLuint) arraySize;
- (void) setTextureName:(NSString*)filename withFormat:(DS_TEXTURE_FILE_FORMAT)format;
- (NSString*) getTextureName;

@end
