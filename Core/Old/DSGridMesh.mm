//
//  DSGridMesh.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGridMesh.h"

@implementation DSGridMesh


- (id) init
{
    if(self = [super init])
    {
        // ...hardcoded vertex size value
        m_vertexSize = 3;
        
        m_color.r = 0.0;
        m_color.g = 1.0;
        m_color.b = 0.0;
        m_color.a = 1.0;
        
        [self setGridSize:100 withCellSize:1];
    }
    
    return self;
}

- (void) setColor:(GLKVector4)color
{
    m_color.r = m_color.r;
    m_color.g = m_color.g;
    m_color.b = m_color.b;
    m_color.a = m_color.a;
    
    return;
}

- (void) setGridSize:(GLuint)size withCellSize:(GLuint)cellSize
{
    m_gridSize = size;
    m_cellSize = cellSize;
    
    //...if the number of lines is not odd, we increase it by one unit
    if (!(m_gridSize % 2))
    {
        ++m_gridSize;
    }
    
    GLint numberOfLines = m_gridSize / m_cellSize;
    
    GLfloat leftSide[m_vertexSize * numberOfLines];
    GLfloat rightSide[m_vertexSize * numberOfLines];
    GLfloat topSide[m_vertexSize * numberOfLines];
    GLfloat bottomSide[m_vertexSize * numberOfLines];
    
    GLfloat xMaxValue =  m_gridSize/2;
    GLfloat zMaxValue =  m_gridSize/2;
    GLfloat xMinValue = - xMaxValue;
    GLfloat zMinValue = - zMaxValue;
    
    for (int i = 0; i < numberOfLines; i++)
    {
        leftSide[3*i] = xMinValue;
        leftSide[3*i+1] = 0;
        leftSide[3*i+2] = zMinValue + i * m_cellSize;
        
        rightSide[3*i] = xMaxValue;
        rightSide[3*i+1] = 0;
        rightSide[3*i+2] = zMinValue + i * m_cellSize;
        
        topSide[3*i] = xMinValue + i * m_cellSize;
        topSide[3*i+1] = 0;
        topSide[3*i+2] = zMinValue;
        
        bottomSide[3*i] = xMinValue + i * m_cellSize;
        bottomSide[3*i+1] = 0;
        bottomSide[3*i+2] = zMaxValue;
    }
    
    // 3 values per vertex, 4 sides of size equal to m_gridSize
    m_vertexArray = (GLfloat *) malloc(4 * m_vertexSize * numberOfLines * sizeof(GLfloat));
    
    for (int i = 0; i < numberOfLines; ++i)
    {
        m_vertexArray[6*i] = topSide[3*i];
        m_vertexArray[6*i+1] = topSide[3*i+1];
        m_vertexArray[6*i+2] = topSide[3*i+2];
        
        m_vertexArray[6*i+3] = bottomSide[3*i];
        m_vertexArray[6*i+4] = bottomSide[3*i+1];
        m_vertexArray[6*i+5] = bottomSide[3*i+2];
    }
    
    for (int i = numberOfLines; i < 2 * numberOfLines; ++i)
    {
        m_vertexArray[6*i] = leftSide[3*(i-numberOfLines)];
        m_vertexArray[6*i+1] = leftSide[3*(i-numberOfLines)+1];
        m_vertexArray[6*i+2] = leftSide[3*(i-numberOfLines)+2];
        
        m_vertexArray[6*i+3] = rightSide[3*(i-numberOfLines)];
        m_vertexArray[6*i+4] = rightSide[3*(i-numberOfLines)+1];
        m_vertexArray[6*i+5] = rightSide[3*(i-numberOfLines)+2];
    }

    return;
}

- (void) draw
{
    if (m_vertexArray != NULL)
    {
        GLboolean isLightingEnabled;
        glGetBooleanv(GL_LIGHTING, &isLightingEnabled);
        
        if (isLightingEnabled)
            glDisable(GL_LIGHTING);

        GLint numberOfLines = m_gridSize / m_cellSize;
        glColor4f(m_color.r, m_color.g, m_color.b, m_color.a);
        GLfloat color[] = {0.0, 1.0, 0.0, 1.0};
        
        glMaterialfv(GL_FRONT, GL_DIFFUSE, color);
        glMaterialfv(GL_FRONT, GL_AMBIENT, color);        
        
        //...enable the processing of vertices arranged in array data
        glEnableClientState(GL_VERTEX_ARRAY);   
        
        //...specify the vertices and colors list
        glVertexPointer(m_vertexSize, GL_FLOAT, 0, m_vertexArray);
        
        //...call the draw elements method (size is the number of elements in the array)
        glDrawArrays(GL_LINES, 0, 4*numberOfLines);
        
        //...disable the client state
        glDisableClientState(GL_VERTEX_ARRAY);

        if (isLightingEnabled)
            glEnable(GL_LIGHTING);

    }
    
    return;
}

- (void) dump
{
    GLint numberOfLines = m_gridSize / m_cellSize;
    
    for (int i = 0; i < 4 * m_vertexSize * numberOfLines; ++i)
        NSLog(@"%f %f %f", m_vertexArray[i], m_vertexArray[i+1], m_vertexArray[i+2]);
    
    return;
}

- (void) dealloc
{
    free(m_vertexArray);
    [super dealloc];
    
    return;
}

@end
