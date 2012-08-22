//
//  DSGestureStatus.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//
#import <Foundation/Foundation.h>

#ifndef GESTURE_TYPES
#define GESTURE_TYPES

typedef enum tag_DSGestureType
{
    GT_NONE,
    GT_PAN_LEFT,
    GT_PAN_RIGHT,
    GT_PAN_UP,
    GT_PAN_DOWN,
    GT_ZOOM_IN,
    GT_ZOOM_OUT,
    GT_ROTATE_LEFT,
    GT_ROTATE_RIGHT,
    GT_ROTATE_UP,
    GT_ROTATE_DOWN,
    GT_ROLL_LEFT,
    GT_ROLL_RIGHT
} 
DSGestureType;

#endif

@interface DSGestureStatus : NSObject
{
    DSGestureType m_currentGesture;    
}

// Singleton Instance
+ (DSGestureStatus *) getInstance;

// Class mMthods
- (DSGestureType) getGesture;
- (void) setGesture:(DSGestureType) gesture;

@end
