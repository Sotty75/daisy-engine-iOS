//
//  DSParametricTrefoilKnot.h
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricSurface.h"

@interface DSParametricTrefoilKnot : DSParametricSurface
{
    GLfloat m_scale;
}

- (id) initWithScale:(GLfloat)scale;

@end
