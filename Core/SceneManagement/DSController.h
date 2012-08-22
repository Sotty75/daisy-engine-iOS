//
//  DSController.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum tag_DS_ANIMATION_REPEAT_TIME
{
    DS_ANIMATION_REPEAT_TIME_CLAMP,
    DS_ANIMATION_REPEAT_TIME_WRAP,
    DS_ANIMATION_REPEAT_TIME_CIRCLE,
    DS_ANIMATION_REPEAT_TIME_QUANTITY,
    DS_ANIMATION_REPEAT_TIME_UNDEFINED
}
DS_ANIMATION_REPEAT_TIME;

@interface DSController : NSObject
{
    NSObject *m_object;
    
    DS_ANIMATION_REPEAT_TIME m_repeatTime;      // default = DS_ANIMATION_REPEAT_TIME_CLAMP
    double m_minTime;                           // default = 0.0
    double m_maxTime;                           // default = 0.0
    double m_phase;                             // default = 0.0
    double m_frequency;                         // default = 0.0
    double m_lastAppTime;
    Boolean m_active;                           // default = YES
    
}

@property (nonatomic, readwrite) DS_ANIMATION_REPEAT_TIME RepeatTime;
@property (nonatomic, readwrite) double MinTime;
@property (nonatomic, readwrite) double MaxTime;
@property (nonatomic, readwrite) double Phase;
@property (nonatomic, readwrite) double Frequency;
@property (nonatomic, readwrite) Boolean Active;

// Controlled object setter
- (void) setObject:(NSObject *)object;

// Controller animation method
- (void) updateWithTimeStep:(double)appTime;

// Helper methods
- (void) getControllerTime:(double)appTime;
@end
