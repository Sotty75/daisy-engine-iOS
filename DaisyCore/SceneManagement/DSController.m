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
@synthesize Object = m_object;

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self == [super init])
    {
        m_repeatTime = DS_ANIMATION_REPEAT_TIME_CLAMP;
        m_minTime = 0.0;
        m_maxTime = 0.0;
        m_phase = 0.0;
        m_frequency = 1.0;
        m_active = YES;
        
        m_object = nil;
        m_lastAppTime = 0.0;
    }
    
    return self;
}

/*
#pragma mark -
#pragma mark Controlled Object Accessors
// The setObject function is used by the object class
// when a controller is attached to it.
- (void) setObject:(NSObject *)object { return; }
*/

#pragma mark -
#pragma mark Object Animation Method
// The updateWithTime method in the controller class is the
// main entry point to modify the state of the attached object.
- (void) updateWithTime:(double)appTime { return; }

#pragma mark -
#pragma mark Helper Methods
// Implements the conversion from the application time to the controller time
// Any derived class has the option of whether or nt to call this in the update function
// This allows to support situations where the time scale expected in the updateWithTime method is different
// than the one provided by the application...for example seconds vs. milliseconds
- (double) getControllerTime:(double)appTime
{
    // ...at first we scale the the time
    // to the expecte unit of measure
    double convertedTime = m_frequency * appTime + m_phase;
    
    // ...dependint on the repeat mode we can scale the current time to our
    // animation range
    switch (m_repeatTime)
    {
        case DS_ANIMATION_REPEAT_TIME_CLAMP:
        {
            if (convertedTime < m_minTime)
                convertedTime = m_minTime;
            else if (convertedTime > m_maxTime)
                convertedTime = m_maxTime;
            
            break;
        }
        case DS_ANIMATION_REPEAT_TIME_WRAP:
        {
            double mult = (convertedTime - m_minTime)/(m_maxTime - m_minTime);
            int integerPart = floor(mult);
            double fractionalPart = mult - integerPart;
            
            convertedTime = m_minTime + fractionalPart * (m_maxTime - m_minTime);
            
            break;
        }
        case DS_ANIMATION_REPEAT_TIME_CYCLE:
        {
            double mult = (convertedTime - m_minTime)/(m_maxTime - m_minTime);
            int integerPart = floor(mult);
            double fractionalPart = mult - integerPart;

            
            if (!(integerPart % 2))
            {
                convertedTime = m_minTime + fractionalPart * (m_maxTime - m_minTime);
            }
            else
            {
                convertedTime = m_maxTime - fractionalPart * (m_maxTime - m_minTime);
            }
            
            break;
        }
        default:
            break;
    }
        
    return convertedTime;
}

@end
