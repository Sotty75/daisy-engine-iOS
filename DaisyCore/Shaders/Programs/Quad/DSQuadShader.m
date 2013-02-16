//
//  DSGlossMapShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSQuadShader.h"

@implementation DSQuadShader


static DSQuadShader *instance = nil;

+ (DSQuadShader*) getInstance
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
            m_programName = @"Quad";   
            m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"Quad"];
            m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"Quad"];
            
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
