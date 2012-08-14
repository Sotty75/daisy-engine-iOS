//
//  DSGridMesh.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>

@interface DSGridMesh : NSObject
{
    //...color components
    GLKVector4 m_color;
    
    //...grid definition
    GLint m_vertexSize;
    GLint m_gridSize;
    GLint m_cellSize;
    GLfloat *m_vertexArray;
}

//...methods used to initialize our mesh data
- (void) setColor:(GLKVector4)color;
- (void) setGridSize:(GLuint)size withCellSize:(GLuint)cellSize;

//...draw the mesh using the glDrawElements method
- (void) draw;

//...dump data for debugging purpose
- (void) dump;




@end
