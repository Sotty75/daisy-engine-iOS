//
//  DSParametricSphere.h
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricSurface.h"

@interface DSParametricSphere : DSParametricSurface
{
    GLfloat m_radius;
}

- (id) initWithRadius:(GLfloat)radius;

@end
