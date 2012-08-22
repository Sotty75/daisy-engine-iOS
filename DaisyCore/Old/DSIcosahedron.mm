//
//  DSIcosahedron.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 2/4/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSIcosahedron.h"

@implementation DSIcosahedron

- (id) init
{
    if (self = [super init])
    {
        GLfloat vertices[]= {
            0, -0.525731, 0.850651,             // vertices[0]
            0.850651, 0, 0.525731,              // vertices[1]
            0.850651, 0, -0.525731,             // vertices[2]
            -0.850651, 0, -0.525731,            // vertices[3]
            -0.850651, 0, 0.525731,             // vertices[4]
            -0.525731, 0.850651, 0,             // vertices[5]
            0.525731, 0.850651, 0,              // vertices[6]
            0.525731, -0.850651, 0,             // vertices[7]
            -0.525731, -0.850651, 0,            // vertices[8]
            0, -0.525731, -0.850651,            // vertices[9]
            0, 0.525731, -0.850651,             // vertices[10]
            0, 0.525731, 0.850651               // vertices[11]
        };
        
        GLfloat colors[] = {
            1.0, 0.0, 0.0, 1.0,
            1.0, 0.5, 0.0, 1.0,
            1.0, 1.0, 0.0, 1.0,
            0.5, 1.0, 0.0, 1.0,
            0.0, 1.0, 0.0, 1.0,
            0.0, 1.0, 0.5, 1.0,
            0.0, 1.0, 1.0, 1.0,
            0.0, 0.5, 1.0, 1.0,
            0.0, 0.0, 1.0, 1.0,
            0.5, 0.0, 1.0, 1.0,
            1.0, 0.0, 1.0, 1.0,
            1.0, 0.0, 0.5, 1.0
        };
        
        GLubyte icosahedronFaces[] = {
            1, 2, 6,
            1, 7, 2,
            3, 4, 5,
            4, 3, 8,
            6, 5, 11,
            5, 6, 10,
            9, 10, 2,
            10, 9, 3,
            7, 8, 9,
            8, 7, 0,
            11, 0, 1,
            0, 11, 4,
            6, 2, 10,
            1, 6, 11,
            3, 5, 10,
            5, 4, 11,
            2, 7, 9,
            7, 1, 0,
            3, 9, 8,
            4, 8, 0,
        };
        
        GLfloat normals[] = {
            0.000000, -0.417775, 0.675974,
            0.675973, 0.000000, 0.417775,
            0.675973, -0.000000, -0.417775,
            -0.675973, 0.000000, -0.417775,
            -0.675973, -0.000000, 0.417775,
            -0.417775, 0.675974, 0.000000,
            0.417775, 0.675973, -0.000000,
            0.417775, -0.675974, 0.000000,
            -0.417775, -0.675974, 0.000000,
            0.000000, -0.417775, -0.675973,
            0.000000, 0.417775, -0.675974,
            0.000000, 0.417775, 0.675973,
        };
        
        m_vertexArray = (GLfloat*) malloc(36 * sizeof(GLfloat));
        m_colorArray = (GLfloat*) malloc(48 * sizeof(GLfloat));
        m_facesArray = (GLubyte*) malloc(60 * sizeof(GLubyte));
        m_normalsArray = (GLfloat*) malloc(36 * sizeof(GLfloat));
        
        memcpy(m_vertexArray, vertices, 36 * sizeof(GLfloat));
        memcpy(m_colorArray, colors, 48 * sizeof(GLfloat));
        memcpy(m_facesArray, icosahedronFaces, 60 * sizeof(GLubyte));
        memcpy(m_normalsArray, normals, 36 * sizeof(GLfloat));
    }
    
    return self;
}


- (void) draw
{

    glLoadIdentity();
    glTranslatef(0.0f,0.0f,-3.0f);  
    glClearColor(0.7, 0.7, 0.7, 1.0);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glEnableClientState(GL_VERTEX_ARRAY);
    glEnableClientState(GL_COLOR_ARRAY);
    glEnableClientState(GL_NORMAL_ARRAY);
    glVertexPointer(3, GL_FLOAT, 0, m_vertexArray);
    glColorPointer(4, GL_FLOAT, 0, m_colorArray);
    glNormalPointer(GL_FLOAT, 0, m_normalsArray);
    glDrawElements(GL_TRIANGLES, 60, GL_UNSIGNED_BYTE, m_facesArray);
    
    glDisableClientState(GL_VERTEX_ARRAY);
    glDisableClientState(GL_COLOR_ARRAY);
    glDisableClientState(GL_NORMAL_ARRAY);
}

- (void) dealloc
{
    free(m_vertexArray);
    free(m_colorArray);
    free(m_facesArray);
    free(m_normalsArray);
    
    [super dealloc];
}

@end
