//
//  DSMesh.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSMeshSurface.h"

@implementation DSMeshSurface

@synthesize VertexCount = m_vertexCount;
@synthesize IndexesArraySize = m_indexesArraySize;
@synthesize TextureName = m_textureName;
@synthesize TextureFormat = m_textureFormat;
@synthesize IndexesArray = m_indexesArray;
@synthesize TextureUVArray = m_textureUVArray;
@synthesize TextureUVArraySize = m_textureUVArraySize;
@synthesize IsTextured = m_isTextured;
@synthesize GeometryFormat = m_geometryFormat;

- (id) initWithName:(NSString*) name
{
    if ((self = [super init]))
    {
        m_name = name;
        m_isTextured = NO;
        m_geometryFormat = DS_GEOMETRYFORMAT_UNKOWN;
        
        m_vertexArray = NULL;
        m_normalsArray = NULL;
        m_textureUVArray = NULL;
        m_indexesArray = NULL;
        
        m_vertexCount = 0;
        m_indexesArraySize = 0;
        m_vertexArraySize = 0;
        m_normalsArraySize = 0;
        m_textureUVArraySize = 0;
    }
    
    return self;
}

- (void) setVertexArrayWithArray:(const GLfloat *)inputArray withSize:(const GLuint) arraySize
{
    // ...free existing referenced memory in the heap
    free(m_vertexArray);
    
    //...set the vertex count value
    m_vertexArraySize = arraySize;
    
    //...reserve memory in the heap for the vertices of the mesh
    m_vertexArray = (GLfloat*)malloc(arraySize * sizeof(GLfloat));
    memcpy(m_vertexArray, inputArray, arraySize * sizeof(GLfloat));

    return;
}

- (void) setNormalArrayWithArray:(const GLfloat *)inputArray withSize:(const GLuint) arraySize
{
    // ...free existing referenced memory in the heap
    free(m_normalsArray);
    
    //...set the vertex count value
    m_normalsArraySize = arraySize;
    m_vertexCount = arraySize / 3;
    
    //...reserve memory in the heap for the vertices of the mesh
    m_normalsArray = (GLfloat*)malloc(arraySize * sizeof(GLfloat));
    memcpy(m_normalsArray, inputArray, arraySize * sizeof(GLfloat));
    
    return;
}

- (void) setTextureArrayWithArray:(const GLfloat *)inputArray withSize:(const GLuint) arraySize
{
    // ...free existing referenced memory in the heap
    free(m_textureUVArray);
    
    //...set the vertex count value
    m_textureUVArraySize = arraySize;
    
    //...reserve memory in the heap for the vertices of the mesh
    m_textureUVArray = (GLfloat*)malloc(arraySize * sizeof(GLfloat));
    memcpy(m_textureUVArray, inputArray, arraySize * sizeof(GLfloat));
    
    return;

}

- (void) setIndexesArrayWithArray:(const GLuint *)inputArray withSize:(const GLuint)arraySize
{
    //...free existing referenced memory in the heap
    free(m_indexesArray);
    
    //...set the elements count
    m_indexesArraySize = arraySize;
    
    //...reserve memory in the heap for the texture coordinates of the mesh
    m_indexesArray = (GLuint*)malloc(arraySize * sizeof(GLuint));
    
    //...copy data from the source array to the mesh destination array
    memcpy(m_indexesArray, inputArray, arraySize * sizeof(GLuint));
    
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

- (void) dealloc
{
    free(m_indexesArray);
    free(m_vertexArray);
    free(m_normalsArray);
    free(m_textureUVArray);
    
    [super dealloc];
}

@end
