//
//  DSGestureStatus.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGestureStatus.h"

@implementation DSGestureStatus


- (DSGestureType) getGesture
{
    @synchronized (self) 
    {
        if (m_currentGesture != 0)
            NSLog(@"Getting Gesture: %d", m_currentGesture);
        
        return m_currentGesture;
	}
}

- (void) setGesture:(DSGestureType) gesture
{
    @synchronized (self) 
    {
        if (gesture != 0)
            NSLog(@"Setting Gesture: %d", gesture);
        
        m_currentGesture = gesture;
	}
}

#pragma mark -
#pragma mark Singleton Instance Management

static DSGestureStatus *instance = nil;

+ (DSGestureStatus*) getInstance 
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
			instance = [[super allocWithZone:zone] init];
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
            m_currentGesture = GT_NONE;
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
