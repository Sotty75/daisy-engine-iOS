//
//  DSVertexColorEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSVertexColorEffect.h"

@implementation DSVertexColorEffect

- (id)initWithRGBsColorArray:(GLfloat*)RGBsColorArray ofSize:(GLuint)size
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_VERTEX_COLOR;
        
        m_colorRGBs = malloc(size*sizeof(GLfloat));
        memcpy(m_colorRGBs, RGBsColorArray, size*sizeof(GLfloat));
    }
    
    return self;
}

- (id)initWithRGBAsColorArray:(GLfloat*)RGBAsColorArray ofSize:(GLuint)size;
{
    if (self = [super init])
    {
        m_colorRGBAs = malloc(size*sizeof(GLfloat));
        memcpy(m_colorRGBs, RGBAsColorArray, size*sizeof(GLfloat));
    }
    
    return self;
}

@end
