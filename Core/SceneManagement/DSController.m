//
//  DSController.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSController.h"

@implementation DSController

@synthesize RepeatTime = m_repeatTime;
@synthesize MinTime = m_minTime;
@synthesize MaxTime = m_maxTime;
@synthesize Phase = m_phase;
@synthesize Frequency = m_frequency;
@synthesize Active = m_active;

#pragma mark -
#pragma mark Controlled Object Accessors
- (void) setObject:(NSObject *)object { return; }

#pragma mark -
#pragma mark Object Animation Method
- (void) updateWithTimeStep:(double)appTime { return; }

#pragma mark -
#pragma mark Helper Methods
- (void) getControllerTime:(double)appTime { return; }

@end
