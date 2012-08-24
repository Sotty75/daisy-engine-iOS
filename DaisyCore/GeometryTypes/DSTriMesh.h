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
}

- (id) initWithObjFile:(NSString*)filename;
- (void) updateModelNormals;
- (void) DrawMeshNormals_OpenGL11;

@end
