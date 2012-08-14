//
//  DSAxisMesh.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSAxisMesh.h"

@implementation DSAxisMesh 

- (id) init
{
    if (self = [super init])
    {
        
        // Six vertices are required to define three lines, one per each axis
        GLfloat vertexArrayData[18] = 
        {
            0.0, 0.0, 0.0, 1.0, 0.0, 0.0,
            0.0, 0.0, 0.0, 0.0, 1.0, 0.0,
            0.0, 0.0, 0.0, 0.0, 0.0, 1.0
        };
        
        // Each vertex has a different color, each color has four components
        GLfloat colorArrayData[24] = 
        {
            1.0, 0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 1.0,
            0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0,
            0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 1.0, 1.0
        };
        
        vertexArray = (GLfloat*)malloc(18*sizeof(GLfloat));
        colorArray = (GLfloat*)malloc(24*sizeof(GLfloat));
        
        memcpy(vertexArray, vertexArrayData, 18*sizeof(GLfloat));
        memcpy(colorArray, colorArrayData, 24*sizeof(GLfloat));
    }
    
    return self;
}

- (void) draw
{
    GLboolean isLightingEnabled;
    glGetBooleanv(GL_LIGHTING, &isLightingEnabled);
    
    if (isLightingEnabled)
        glDisable(GL_LIGHTING);
    
    
    glVertexPointer(3, GL_FLOAT, 0, vertexArray);
    glColorPointer(4, GL_FLOAT, 0, colorArray);
    glEnableClientState(GL_VERTEX_ARRAY);
    glEnableClientState(GL_COLOR_ARRAY);
    
    // ..Draw three lines, one per each axis
    glDrawArrays(GL_LINES, 0, 6);
    
    glDisableClientState(GL_VERTEX_ARRAY);
    glDisableClientState(GL_COLOR_ARRAY);

    
    if (isLightingEnabled)
        glEnable(GL_LIGHTING);
}

- (void) dealloc
{
    free(vertexArray);
    free(colorArray);
    
    [super dealloc];
}

@end
