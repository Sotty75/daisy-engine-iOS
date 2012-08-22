//
//  DSParametricCone.h
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricSurface.h"

@interface DSParametricCone : DSParametricSurface
{
    GLfloat m_height;
    GLfloat m_radius;
}

- (id) initWithHeight:(GLfloat)height andRadius:(GLfloat)radius;

@end


