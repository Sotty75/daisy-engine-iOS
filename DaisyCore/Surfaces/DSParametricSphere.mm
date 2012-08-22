//
//  DSParametricSphere.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricSphere.h"

@implementation DSParametricSphere

- (id) initWithRadius:(GLfloat)radius
{
    if (self = [super init])
    {
         m_name = @"Sphere";
        m_radius = radius;
        
        ParametricInterval interval = { GLKVector2Make(20, 20), GLKVector2Make(PI, 2*PI), GLKVector2Make(20, 35) };
        [self setInterval:interval];
    }
    
    return self;
}


- (GLKVector3) evaluate:(GLKVector2)domain
{
    GLfloat u = domain.x, v = domain.y;
    GLfloat x = m_radius * sin(u) * cos(v);
    GLfloat y = m_radius * cos(u);
    GLfloat z = m_radius * -sin(u) * sin(v);
    
    return GLKVector3Make(x, y, z);
}
@end
