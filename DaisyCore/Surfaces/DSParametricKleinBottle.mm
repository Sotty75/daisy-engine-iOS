//
//  DSKleinBottle.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricKleinBottle.h"

@implementation DSParametricKleinBottle

- (id) initWithScale:(GLfloat)scale
{
    if (self = [super init])
    {
        m_name = @"Klein Bottle";
        m_scale = scale;
        ParametricInterval interval = { GLKVector2Make(20, 20), GLKVector2Make(2*PI, 2*PI), GLKVector2Make(15, 50) };
        
        [self setInterval:interval];
    }
    
    return self;
    
}

- (GLKVector3) evaluate:(GLKVector2)domain
{
    GLfloat v = 1 - domain.x;
    GLfloat u = domain.y;
    
    GLfloat x0 = 3 * cos(u) * (1 + sin(u)) + (2 * (1 - cos(u) / 2)) * cos(u) * cos(v);
    GLfloat y0  = 8 * sin(u) + (2 * (1 - cos(u) / 2)) * sin(u) * cos(v);
    GLfloat x1 = 3 * cos(u) * (1 + sin(u)) + (2 * (1 - cos(u) / 2)) * cos(v + PI);
    GLfloat y1 = 8 * sin(u);
    
    GLKVector3 range;
    range.x = u < PI ? x0 : x1;
    range.y = u < PI ? -y0 : -y1;
    range.z = (-2 * (1 - cos(u) / 2)) * sin(v);
    
    return GLKVector3MultiplyScalar(range, m_scale);
}

- (GLboolean) invertNormal:(GLKVector2)domain
{
    return domain.y > 3 * PI / 2;
}

@end
