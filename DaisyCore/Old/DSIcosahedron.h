//
//  DSIcosahedron.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 2/4/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>

@interface DSIcosahedron : NSObject
{    
    //...solid definition
    GLfloat *m_vertexArray;
    GLfloat *m_colorArray;
    GLfloat *m_normalsArray;
    GLubyte *m_facesArray;
}

//...draw the mesh using the glDrawElements method
- (void) draw;

@end;