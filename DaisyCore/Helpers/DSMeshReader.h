//
//  DSMeshReader.h
//  PGCourseEditor
//
//  Created by Luca Paolo Sotgiu on 12/26/11.
//  Copyright (c) 2011 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSMeshSurface.h"
#import "DSTypes.h"
#include "math.h"

typedef enum tag_ObjLineType
{
    LT_VERTEX,
    LT_VERTEX_TEXTURE,
    LT_VERTEX_NORMAL,
    LT_FACE,
    LT_UNDEFINED
} ObjLineType;

typedef struct tag_ElementIndex
{
    GLuint vertexIndex;
    GLuint textureIndex;
    GLuint normalIndex;
    GLuint mainIndex;
    GLuint occurrence;
} ElementIndex;


@interface DSMeshReader : NSObject
{
    BOOL m_isTextured;
    NSString *m_fileName;
    NSString *m_textureName;
    
    //...compressed OBJ data
    NSMutableArray *m_vertexArray;
    NSMutableArray *m_vertexTextureArray;
    NSMutableArray *m_vertexNormalArray;
        
    //...index array
    NSMutableArray *m_elementIndexesArray; //..array di elementi elementIndex
    NSMutableArray *m_commonVertexArray;
    
    //...vertex and normals data
    GLfloat *m_cStyleVertexArray;
    GLfloat *m_cStyleNormalsArray;
    GLfloat *m_cStyleTextureUVArray;
    
    //...indexes definition
    GLuint m_nextIndex;
    GLuint m_maxIndex;
    
    //...texture data
    DSGeometryFormat m_geometryFormat;
    void *m_textureData;
}

@property (strong) NSString *m_fileName;

- (DSMeshSurface *) CreateMeshFromObj:(NSString *)filename;
- (void) updateElementIndexesArray:(NSMutableArray*)newElement;

@end
