//
//  DSGestureManager.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/9/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GLKit/GLKit.h>
#include "DSGestureStatus.h"

typedef enum tag_DSGestureTouchCount
{
    DS_TOUCH_COUNT_ZERO,
    DS_TOUCH_COUNT_SINGLE,
    DS_TOUCH_COUNT_DOUBLE
} DSGestureTouchCount;

@interface DSGestureManager : UIGestureRecognizer
{
    DSGestureStatus *gestureStatus;
    
    // Gestures Recognition Objects
    UIView *targetView;
    NSInteger touchesCurrentDistance;
    NSInteger touchesPreviousDistance;
    DSGestureTouchCount touchCount;
    
    CGPoint startDragPoint;
}

@property (nonatomic, strong) UIView *targetView;
@property (nonatomic, assign) CGPoint startTouchPosition;
@property (nonatomic, assign) DSGestureTouchCount touchCount;

// Instance Lifecyle Methods
- (id) initWithView:(UIView *)view;

- (void) touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event;
- (void) touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event;
- (void) touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event;
- (void) touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event;

- (int) getPointsDistanceFrom:(CGPoint)pointOne to:(CGPoint)pointTwo;
@end



