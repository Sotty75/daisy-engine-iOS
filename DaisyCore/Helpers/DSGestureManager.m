//
//  DSGestureManager.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/9/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGestureManager.h"

@implementation DSGestureManager

@synthesize targetView;
@synthesize startTouchPosition;
@synthesize touchCount;

#pragma mark -
#pragma mark Touches Handling

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event
{
    // First filter on the touch type
    NSInteger numberOfTouches = [[event allTouches] count];
    switch (numberOfTouches)
    {
        case 1:
        {
            self.touchCount = DS_TOUCH_COUNT_SINGLE;
            UITouch *touch = [touches anyObject];
            startDragPoint = [touch locationInView:targetView];
            break;
        }
        case 2:
            self.touchCount = DS_TOUCH_COUNT_DOUBLE;
            break;
        default:
            self.touchCount = DS_TOUCH_COUNT_ZERO;
            break;
    }
    return;
}

- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event
{   
    // ... update the gesture type
    
    switch (self.touchCount) 
    {
        case DS_TOUCH_COUNT_SINGLE:
        {
            UITouch *aTouch = [touches anyObject];
            CGPoint loc = [aTouch locationInView:targetView];
            CGPoint prevloc = [aTouch previousLocationInView:targetView];
            
            float deltaX = loc.x - prevloc.x;
            float deltaY = loc.y - prevloc.y;
            float minDelta = 2;
            
            if (abs(deltaX) > abs(deltaY))
            {
                //...horizontal drag
                if (abs(deltaX) > minDelta)
                {
                    if (deltaX > 0)
                        [gestureStatus setGesture:GT_PAN_LEFT];
                    else
                        [gestureStatus setGesture:GT_PAN_RIGHT];
                }
            }
            else if (abs(deltaX) < abs(deltaY))
            {
                //...vertical drag
                if (abs(deltaY) > minDelta)
                {
                    if (deltaY > 0)
                        [gestureStatus setGesture:GT_PAN_UP];
                    else
                        [gestureStatus setGesture:GT_PAN_DOWN];
                }
            }
            else 
                [gestureStatus setGesture:GT_NONE];
            break;            
        }
        case DS_TOUCH_COUNT_DOUBLE:
        {
            //...check distance between touch points
            //...if distance is constant and less than threshold >> dolly camera in given direction
            //...if distance is constant and higer than threshold >> roll camera left/right
            //...if distance is changing >> pinch >> zoom in/out camera
            break;
        }
        default:
            break;
    }
    

    return;
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event
{
    [gestureStatus setGesture:GT_NONE];
    return;
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event
{
    [gestureStatus setGesture:GT_NONE];
}

- (int) getPointsDistanceFrom:(CGPoint)pointOne to:(CGPoint)pointTwo
{
    
    float xSquared = pow(abs(pointOne.x - pointTwo.x), 2);
    float ySquared = pow(abs(pointOne.y - pointTwo.y), 2);
    
    return (int) sqrt(xSquared + ySquared);
}

#pragma mark -
#pragma mark Instance Lifecycle Management

- (id) initWithView:(UIView *)view
{
    if ((self = [super init])) 
    {
        targetView = view;
        touchCount = DS_TOUCH_COUNT_ZERO;

        gestureStatus = [DSGestureStatus getInstance];
    }
    
    return self;
}

- (void) dealloc
{
    [targetView release];
    
	[super dealloc];
}

@end
