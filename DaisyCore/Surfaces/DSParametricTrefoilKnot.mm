//
//  DSParametricTrefoilKnot.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricTrefoilKnot.h"

@implementation DSParametricTrefoilKnot

- (id) initWithScale:(GLfloat)scale
{
    if (self = [super init])
    {
         m_name = @"Knot";
        m_scale = scale;
        ParametricInterval interval = { GLKVector2Make(60, 15), GLKVector2Make(2*PI, 2*PI), GLKVector2Make(100, 8) };

        [self setInterval:interval];
    }
    
    return self;

}

- (GLKVector3) evaluate:(GLKVector2)domain
{
    const GLfloat a = 0.5f;
    const GLfloat b = 0.3f;
    const GLfloat c = 0.5f;
    const GLfloat d = 0.1f;
    GLfloat u = (2*PI - domain.x) * 2;
    GLfloat v = domain.y;
    
    GLfloat r = a + b * cos(1.5f * u);
    GLfloat x = r * cos(u);
    GLfloat y = r * sin(u);
    GLfloat z = c * sin(1.5f * u);
    
    GLKVector3 dv;
    dv.x = -1.5f * b * sin(1.5f * u) * cos(u) - (a + b * cos(1.5f * u)) * sin(u);
    dv.y = -1.5f * b * sin(1.5f * u) * sin(u) + (a + b * cos(1.5f * u)) * cos(u);
    dv.z = 1.5f * c * cos(1.5f * u);
    
    GLKVector3 q = GLKVector3Normalize(dv);
    GLKVector3 qvn = GLKVector3Normalize(GLKVector3Make(q.y, -q.x, 0));
    GLKVector3 ww = GLKVector3CrossProduct(q, qvn);
    
    GLKVector3 range;
    range.x = x + d * (qvn.x * cos(v) + ww.x * sin(v));
    range.y = y + d * (qvn.y * cos(v) + ww.y * sin(v));
    range.z = z + d * ww.z * sin(v);
    
    return GLKVector3MultiplyScalar(range, m_scale);
}


@end
