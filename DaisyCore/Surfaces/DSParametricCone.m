//
//  DSParametricCone.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricCone.h"

@implementation DSParametricCone

- (id) initWithHeight:(GLfloat)height andRadius:(GLfloat)radius
{
    if (self = [super init])
    {
        m_name = @"Cone";
        m_height = height;
        m_radius = radius;
        
        ParametricInterval interval = { GLKVector2Make(20, 20), GLKVector2Make(2*PI, 1), GLKVector2Make(30, 20) };
        [self setInterval:interval];
    }
    
    return self;
}

- (GLKVector3) evaluate:(GLKVector2)domain
{
    GLfloat u = domain.x, v = domain.y;
    GLfloat x = m_radius * (1 - v) * cos(u);
    GLfloat y = m_height * (v - 0.5f);
    GLfloat z = m_radius * (1 - v) * -sin(u);
 
    return GLKVector3Make(x, y, z);
}

@end
