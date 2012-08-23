//
//  DSOpenGLView.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GLKit/GLKit.h>
#import <QuartzCore/QuartzCore.h>
#import "mach/mach_time.h"
#import "DSGestureManager.h"
#import "DSApplicationEngine.h"
#import "DSResourceManager.h"
#import "DSGlobalSettings.h"

@interface DSOpenGLView : UIView
{
@private
    EAGLContext* m_context;
    double m_startTime;
    double m_timeStamp;
    
    DSApplicationEngine *m_applicationEngine;  
    DSGestureManager *m_gestureManager;
    DSResourceManager *m_resourceManager;
}

- (void) drawView:(CADisplayLink*) displayLink;
- (void) didRotate:(NSNotification*) notification;

@end

