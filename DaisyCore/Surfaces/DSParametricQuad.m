//
//  DSParametricCone.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricQuad.h"

@implementation DSParametricQuad

- (id) initWithSize:(GLfloat)size;
{
    if (self = [super init])
    {
        m_name = @"Quad";
        m_size = GLKVector2Make(size, size);
        
        ParametricInterval interval = { GLKVector2Make(2, 2), GLKVector2Make(1, 1), GLKVector2Make(1, 1) };
        [self setInterval:interval];
    }
    
    return self;
}

- (GLKVector3) evaluate:(GLKVector2)domain      
{
    GLfloat x = (domain.x - 0.5)*m_size.x;
    GLfloat y = (domain.y - 0.5)*m_size.y;
    
    return GLKVector3Make(x, y, 0);
}

@end
