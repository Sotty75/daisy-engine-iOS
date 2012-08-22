//
//  DSMobiusStrip.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricMobiusStrip.h"

@implementation DSParametricMobiusStrip

- (id) initWithScale:(GLfloat)scale
{
    if (self = [super init])
    {
         m_name = @"Mobius Strip";
        m_scale = scale;
        ParametricInterval interval = { GLKVector2Make(40, 20), GLKVector2Make(2*PI, 2*PI), GLKVector2Make(40, 15) };
        
        [self setInterval:interval];
    }
    
    return self;
    
}

- (GLKVector3) evaluate:(GLKVector2)domain
{
    GLfloat u = domain.x;
    GLfloat t = domain.y;
    GLfloat major = 1.25;
    GLfloat a = 0.125f;
    GLfloat b = 0.5f;
    GLfloat phi = u / 2;
    
    // General equation for an ellipse where phi is the angle
    // between the major axis and the X axis.
    GLfloat x = a * cos(t) * cos(phi) - b * sin(t) * sin(phi);
    GLfloat y = a * cos(t) * sin(phi) + b * sin(t) * cos(phi);
    
    // Sweep the ellipse along a circle, like a torus.
    GLKVector3 range;
    range.x = (major + x) * cos(u);
    range.y = (major + x) * sin(u);
    range.z = y;
    
    return GLKVector3MultiplyScalar(range, m_scale);
}


@end
