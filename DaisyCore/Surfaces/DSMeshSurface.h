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
    GLuint m_interleavedArraySize;
    GLuint m_vertexCount;
    GLuint m_indexesArraySize;
    
    // Changes for iOS implementation
    NSString *m_textureName;
    DS_TEXTURE_FILE_FORMAT m_textureFormat;
    
@public
    GLuint *m_indexesArray;
    GLfloat *m_interleavedArray; // [vx,vy,vz,nx,ny,nz,tx,ty];
}

@property (nonatomic, readwrite) GLuint InterleavedArraySize;
@property (nonatomic, readwrite) GLuint VertexCount;
@property (nonatomic, readwrite) GLuint IndexesArraySize;
@property (nonatomic, retain) NSString *TextureName;
@property (nonatomic, readwrite) DS_TEXTURE_FILE_FORMAT TextureFormat;
@property (nonatomic, readwrite) GLuint *IndexesArray;
@property (nonatomic, readwrite) GLfloat *InterleavedArray;

//..initialization method
- (id) initWithName:(NSString*) name;

//..mesh creation methods
- (void) setIndexesArrayWithArray:(const GLuint *)inputArray withSize:(const GLuint) arraySize;
- (void) setInterleavedArrayWithArray:(const GLfloat *)inputArray withSize:(const GLuint) arraySize;
- (void) setTextureName:(NSString*)filename withFormat:(DS_TEXTURE_FILE_FORMAT)format;
- (NSString*) getTextureName;

@end
