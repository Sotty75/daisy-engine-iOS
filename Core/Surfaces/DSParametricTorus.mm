//
//  DSParametricTorus.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricTorus.h"

@implementation DSParametricTorus

- (id) initWithMajorRadius:(GLfloat)major andMinorRadius:(GLfloat)minor
{
    if (self = [super init])
    {
         m_name = @"Torus";
        m_majorRadius = major;
        m_minorRadius = minor;
        
        ParametricInterval interval = { GLKVector2Make(20, 20), GLKVector2Make(2*PI, 2*PI), GLKVector2Make(40, 10) };
        [self setInterval:interval];
    }
    
    return self;
}


- (GLKVector3) evaluate:(GLKVector2)domain
{
    const GLfloat major = m_majorRadius;
    const GLfloat minor = m_minorRadius;
    
    GLfloat u = domain.x, v = domain.y;
    GLfloat x = (major + minor * cos(v)) * cos(u);
    GLfloat y = (major + minor * cos(v)) * sin(u);
    GLfloat z = minor * sin(v);
   
    return GLKVector3Make(x, y, z);
}


@end
