//
//  DSBumpMappingShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSShadowMapShader.h"

@implementation DSShadowMapShader


static DSShadowMapShader *instance = nil;

+ (DSShadowMapShader*) getInstance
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
            m_programName = @"ShadowMap";            
            m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"ShadowMap"];
            m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"ShadowMap"];
            
            [self createProgram];
        }
        
        return self;
    }
}

- (id) copyWithZone:(NSZone *)zone
{
	return self;
}

- (oneway void) release
{
    return;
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
