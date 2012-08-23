//
//  DSInputManager.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSInputManager.h"

@implementation DSInputManager

@synthesize Controllers = m_inputControllers;

#pragma mark -
#pragma mark Singleton Instance Management

static DSInputManager *instance = nil;

+ (DSInputManager*) getInstance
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

- (void) setController:(DSInputController*)controller
{
    @synchronized(self)
	{
        [m_inputControllers addObject:controller];
	}
}

- (void) removeController:(DSInputController*)controller
{
    @synchronized(self)
	{
        [m_inputControllers removeObject:controller];
	}
}

- (void) removeAllControllers
{
    @synchronized(self)
	{
        [m_inputControllers removeAllObjects];
	}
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
            m_inputControllers = [[NSMutableArray alloc] init];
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
