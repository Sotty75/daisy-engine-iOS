//
//  DSMesh.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSMeshSurface.h"

@implementation DSMeshSurface

@synthesize InterleavedArraySize = m_interleavedArraySize;
@synthesize VertexCount = m_vertexCount;
@synthesize IndexesArraySize = m_indexesArraySize;
@synthesize TextureName = m_textureName;
@synthesize TextureFormat = m_textureFormat;
@synthesize IndexesArray = m_indexesArray;
@synthesize InterleavedArray = m_interleavedArray;
@synthesize TextureUVArray = m_textureUVArray;
@synthesize TextureUVArraySize = m_textureUVArraySize;

- (id) initWithName:(NSString*) name
{
    if ((self = [super init]))
    {
        m_name = name;
        
        m_interleavedArray = NULL;
        m_indexesArray = NULL;
    }
    
    return self;
}

//...methods used to initialize our mesh data
- (void) setInterleavedArrayWithArray:(const GLfloat *)inputArray withSize:(const GLuint) arraySize
{
    // ...free existing referenced memory in the heap
    free(m_interleavedArray);
    
    //...set the vertex count value
    m_interleavedArraySize = (arraySize / 8) * 6;
    m_textureUVArraySize = (arraySize / 8) * 2;
    
    // ...set the input array size in bytes
    GLuint arraySizeInBytes = (arraySize / 8) * 6 * sizeof(GLfloat);
    GLuint textureArraySizeInBytes = (arraySize / 8) * 2 * sizeof(GLfloat);
    
    m_vertexCount = m_interleavedArraySize / 6; //...we have 6 floats per vertex
    
    //...reserve memory in the heap for the vertices of the mesh
    m_interleavedArray = (GLfloat*)malloc(arraySizeInBytes);
    m_textureUVArray = (GLfloat*)malloc(textureArraySizeInBytes);
    
    for (int i = 0; i < m_vertexCount; i++)
    {
        memcpy(m_interleavedArray+6*i, inputArray+8*i, 6*sizeof(GLfloat));
        memcpy(m_textureUVArray+2*i, (inputArray+6)+8*i, 2*sizeof(GLfloat));
    }
    
    return;
}

- (void) setIndexesArrayWithArray:(const GLuint *)inputArray withSize:(const GLuint)arraySize
{
    //...free existing referenced memory in the heap
    free(m_indexesArray);
    
    //...set the elements count
    m_indexesArraySize = arraySize;
    
    //...set the input array size in bytes
    GLuint arraySizeInBytes = arraySize * sizeof(GLuint);
    
    //...reserve memory in the heap for the texture coordinates of the mesh
    m_indexesArray = (GLuint*)malloc(arraySizeInBytes);
    
    //...copy data from the source array to the mesh destination array
    memcpy(m_indexesArray, inputArray, arraySizeInBytes);
    
    return;
}

- (void) setTextureName:(NSString*)filename withFormat:(DS_TEXTURE_FILE_FORMAT)format
{
    m_textureName = filename;
    m_textureFormat = format;
}

- (NSString*) getTextureName
{
    return m_textureName;
}

- (GLint) getVertexBufferSize
{
    return m_interleavedArraySize;
}

- (GLint) getIndexBufferSize
{
    return m_indexesArraySize;
}

- (GLvoid) generateVertices:(GLfloat **)vertices withFlag:(GLchar)flags
{
    *vertices = (GLfloat *)malloc(m_interleavedArraySize*sizeof(GLfloat));
    
    for (int i = 0; i < m_interleavedArraySize; i++)
    {
        (*vertices)[i] = m_interleavedArray[i];
    }
    
    return;
}

- (GLvoid) generateTriangleIndices:(GLushort **)indices
{
    *indices = (GLushort *)malloc(m_indexesArraySize*sizeof(GLushort));
    
    for (int i = 0; i < m_indexesArraySize; i++)
    {
        (*indices)[i] = m_indexesArray[i];
    }
    
    
    return;
}

- (GLint) getTriangleIndexCount
{
    return m_indexesArraySize;
}

- (void) dealloc
{
    free(m_indexesArray);
    free(m_interleavedArray);
    free(m_textureUVArray);
    
    [super dealloc];
}

@end
