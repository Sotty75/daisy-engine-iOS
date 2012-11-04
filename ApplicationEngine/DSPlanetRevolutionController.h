//
//  DSPlanetRevolutionController.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/11/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSController.h"
#import "DSGeometry.h"

@interface DSPlanetRevolutionController : DSController
{
    GLfloat m_distance;
    GLfloat m_height;
}

@property (nonatomic, readwrite) GLfloat Distance;
@property (nonatomic, readwrite) GLfloat Height;

@end
