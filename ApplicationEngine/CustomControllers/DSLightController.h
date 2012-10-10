//
//  DSLightController.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSController.h"
#import "DSLight_New.h"

@interface DSLightController : DSController
{
    GLfloat m_distance;
    GLfloat m_height;
}

@property (nonatomic, readwrite) GLfloat Distance;
@property (nonatomic, readwrite) GLfloat Height;

@end
