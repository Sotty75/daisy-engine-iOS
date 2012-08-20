//
//  DSTriMesh.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGeometry_New.h"
#import "DSMeshReader.h"
#import "DSMeshSurface.h"

@interface DSTriMesh : DSGeometry_New
{
    //...local arrays used for normals update logic
    GLfloat *m_vertexArray;
    GLfloat *m_normalsArray;
    
    //...number of triangles to be rendered in the drawElements call
    GLint m_trianglesCount;
}

@property (nonatomic, readwrite) GLint TrianglesCount;


- (id) initWithObjFile:(NSString*)filename;
- (void) updateModelNormals;


@end
