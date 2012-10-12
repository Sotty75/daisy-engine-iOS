//
//  DSPlanetRevolutionController.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/11/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSPlanetRevolutionController.h"

@implementation DSPlanetRevolutionController

@synthesize Distance = m_distance;
@synthesize Height = m_height;

- (id) init
{
    if (self = [super init])
    {
        m_distance = 50;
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
        [planet.LocalTransform setTranslateTransform:GLKVector3Make(m_distance * cosf(2 * PI * self.Frequency * appTime), m_height, m_distance * sinf(2 * PI * self.Frequency * appTime))];
    }
    return;
}

@end
