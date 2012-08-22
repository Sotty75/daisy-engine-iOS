//
//  DSParametricTorus.h
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricSurface.h"

@interface DSParametricTorus : DSParametricSurface
{
    GLfloat m_majorRadius;
    GLfloat m_minorRadius;
}

- (id) initWithMajorRadius:(GLfloat)major andMinorRadius:(GLfloat)minor;

@end
