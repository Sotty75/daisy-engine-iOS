//
//  DSTestShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 1/11/13.
//  Copyright (c) 2013 Sotty Systems. All rights reserved.
//

#import "DSTestShader.h"

@implementation DSTestShader

static DSTestShader *instance = nil;

+ (DSTestShader*) getInstance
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
            m_programName = @"Test";
            m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"Test"];
            m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"Test"];
            
            [self createProgram];
        }
        
        return self;
    }
}

- (oneway void) release
{
    return;
}

- (id) copyWithZone:(NSZone *)zone
{
	return self;
}

- (id) retain
{
	return self;
}

- (NSUInteger) retainCount
{
	return 1;
}



@end
