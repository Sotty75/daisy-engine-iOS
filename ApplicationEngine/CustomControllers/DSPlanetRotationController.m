//
//  DSPlanetController.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/10/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSPlanetRotationController.h"

@implementation DSPlanetRotationController

@synthesize Distance = m_distance;
@synthesize Height = m_height;

- (id) init
{
    if (self = [super init])
    {
        m_distance = 0;
        m_height = 0;
    }
    
    return self;
}

#pragma mark -
#pragma mark Attached Controllers Update
- (void) updateWithTime:(double)appTime
{
    if (self.Object != nil)
    {
        DSSpatial* planet = (DSSpatial*)self.Object;
        GLKMatrix3 rotation = GLKMatrix3MakeRotation(2 * PI * self.Frequency * appTime, 0, 1, 0.2);
        planet.LocalTransform.Rotate = rotation;
    }
    return;
}


@end
