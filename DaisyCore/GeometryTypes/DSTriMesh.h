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
#import "DSTextureEffect.h"

@interface DSTriMesh : DSGeometry_New
{
    //...local arrays used for normals update logic
    GLfloat *m_vertexArray;
    GLfloat *m_normalsArray;
 
@public
    //...tangent space basis array
    GLfloat *m_tangentArray;
    GLuint m_trianglesCount;
    GLuint m_tangentArraySize;
    GLuint m_tangentArrayVBO;

    
}

- (id) initWithObjFile:(NSString*)filename;
- (void) calculateTangentArrayForTextureUnit:(GLuint)unit;
- (void) calculateNormalsArray;

//...debug geometry methods
- (void) dumpGeometryInfo;
- (void) drawMeshNormalsWithOpenGL11;
@end
