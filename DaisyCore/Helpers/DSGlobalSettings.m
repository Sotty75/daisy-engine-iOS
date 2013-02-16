//
//  DSGestureManager.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/9/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalSettings.h"

@implementation DSGlobalSettings

@synthesize RendererVersion = m_rendererVersion;
@synthesize CurrentViewport = m_currentViewport;
@synthesize ScreenWidth = m_screenWidth;
@synthesize ScreenHeight = m_screenHeight;
@synthesize RenderTextureWidth = m_renderTextureWidth;
@synthesize RenderTextureHeight = m_renderTextureHeight;

@synthesize ElapsedSeconds = m_elapsedSeconds;
@synthesize ForceES1 = m_forceES1;

#pragma mark -
#pragma mark Singleton Instance Management

static DSGlobalSettings *instance = nil;

+ (DSGlobalSettings*) getInstance 
{
	@synchronized (self) 
    {
		if (instance == nil) 
        {
			instance = [[self alloc] init];
		}
	}
	
	return instance;
}

+ (id) allocWithZone:(NSZone *)zone 
{
	@synchronized(self) 
    {
		if (instance == nil)
        {
			instance = [super allocWithZone:zone];
			return instance;
		}
	}
	return nil;
}

- (id) init 
{
	@synchronized(self) 
	{
		if ((self = [super init])) 
		{
            m_currentViewport = [[DSViewport alloc] init];
            
            m_renderTextureWidth = 700;
            m_renderTextureHeight = 700;
        }
        
        return self;
    }
}

- (id) copyWithZone:(NSZone *)zone 
{
	return self;
}

- (id) retain 
{
	return self;
}

- (oneway void) release 
{
    return;
}

- (id) autorelease 
{
	return self;
}

- (NSUInteger) retainCount 
{
	return NSUIntegerMax;
}

@end
