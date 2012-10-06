//
//  DSOpenGLView.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSOpenGLView.h"

const BOOL ForceES1 = NO;

@implementation DSOpenGLView

+ (Class) layerClass
{
    return [CAEAGLLayer class]; 
}

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    
    if (self) 
    {
        DSGlobalSettings *settings = [DSGlobalSettings getInstance];
        settings.ForceES1 = ForceES1;
        
        //...initialize OpenGL context
        CAEAGLLayer* eaglLayer = (CAEAGLLayer*) super.layer;
        eaglLayer.opaque = YES;
        
        EAGLRenderingAPI api = kEAGLRenderingAPIOpenGLES2;
        m_context = [[EAGLContext alloc] initWithAPI:api]; 
        
        if (!m_context || ForceES1)
        {
            api = kEAGLRenderingAPIOpenGLES1;
            m_context = [[EAGLContext alloc] initWithAPI:api];
        }
        
        if (!m_context || ![EAGLContext setCurrentContext:m_context]) 
        {
            [self release];
            return nil; 
        }

        m_applicationEngine = (DSApplicationEngine *)[[DSApplicationEngine alloc] init];

        if (api == kEAGLRenderingAPIOpenGLES1)
        {
            settings.RendererVersion = OpenGLES11;
            [m_applicationEngine createRendererVersion:OpenGLES11 ForContext:m_context fromDrawable:eaglLayer];
        }
        else
        {
            settings.RendererVersion = OpenGLES20;
            [m_applicationEngine createRendererVersion:OpenGLES20 ForContext:m_context fromDrawable:eaglLayer];
        }
        
        //...enable multitouch management
        self.multipleTouchEnabled = YES;
        m_gestureManager = [[DSGestureManager alloc] initWithView:self];
        m_resourceManager = [DSResourceManager getInstance];

        //...create a link between my rendering class and the application running loop
        m_startTime = CACurrentMediaTime();
        m_timeStamp = m_startTime;
        CADisplayLink *displayLink;
        displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(drawView:)]; //...bind my rendering method to the link
        [displayLink addToRunLoop:[NSRunLoop currentRunLoop] forMode:NSDefaultRunLoopMode];     //...bind the link to the current run loop
        
        //...register my application to respond to device rotation events
        [[UIDevice currentDevice] beginGeneratingDeviceOrientationNotifications];
        [[NSNotificationCenter defaultCenter] 
         addObserver:self 
         selector:@selector(didRotate:) 
         name:UIDeviceOrientationDidChangeNotification 
         object:nil];
        
    }
    
    return self;
}

- (void) drawView:(CADisplayLink*) displayLink
{
    if (displayLink != nil) 
    {
        DSGlobalSettings *settings = [DSGlobalSettings getInstance];
        settings.ElapsedSeconds = displayLink.timestamp - m_timeStamp;
        m_timeStamp = displayLink.timestamp;

        // Animate and rendering
        [m_applicationEngine updateAnimation:m_timeStamp];
        [m_applicationEngine render];
        
        // Present rendering to user
        [m_context presentRenderbuffer:GL_RENDERBUFFER];
    }
 
    return;
}


- (void) didRotate:(NSNotification*) notification
{
    // UIDeviceOrientation orientation = [[UIDevice currentDevice] orientation]; 
    // [m_applicationEngine onRotate:(DSDeviceOrientation)orientation];
    
    [self drawView: nil];
}


- (void) dealloc
{
    if ([EAGLContext currentContext] == m_context)
        [EAGLContext setCurrentContext:nil];
    
    [m_context release];
    [m_applicationEngine release];
    [m_gestureManager release];
    
    [super dealloc]; 
}

#pragma mark -
#pragma mark Gestures Management Methods
- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event
{
    // [m_gestureManager touchesBegan:touches withEvent:event];
    
    UITouch *touch = [touches anyObject];
    CGPoint location = [touch locationInView:self];
    [m_applicationEngine onFingerDown:GLKVector2Make(location.x, location.y)];
}

- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event
{   
    // [m_gestureManager touchesMoved:touches withEvent:event];
    
    UITouch *touch = [touches anyObject];
    CGPoint previous = [touch previousLocationInView:self];
    CGPoint current = [touch locationInView:self];
    [m_applicationEngine onFingerMoveFrom:GLKVector2Make(previous.x, previous.y) 
                                       to:GLKVector2Make(current.x, current.y)];
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event
{
    // [m_gestureManager touchesEnded:touches withEvent:event];

    UITouch *touch = [touches anyObject];
    CGPoint location = [touch locationInView:self];
    [m_applicationEngine onFingerUp:GLKVector2Make(location.x, location.y)];

}

@end
