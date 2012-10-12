//
//  DSPlanetController.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/10/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSController.h"
#import "DSGeometry_New.h"

@interface DSPlanetRotationController : DSController
{
    GLfloat m_distance;
    GLfloat m_height;
}

@property (nonatomic, readwrite) GLfloat Distance;
@property (nonatomic, readwrite) GLfloat Height;

@end
