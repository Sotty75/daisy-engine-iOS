//
//  DSVertexLightingShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSUniformColorShader.h"

@implementation DSUniformColorShader

static DSUniformColorShader *instance = nil;

+ (DSUniformColorShader*) getInstance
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
            m_programName = @"UniformColor";
            m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"UniformColor"];
            m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"UniformColor"];
            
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
