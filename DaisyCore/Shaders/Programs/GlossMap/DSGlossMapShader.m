//
//  DSGlossMapShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlossMapShader.h"

@implementation DSGlossMapShader

static DSGlossMapShader *instance = nil;

+ (DSGlossMapShader*) getInstance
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
            m_programName = @"GlossMap";
            m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"GlossMap"];
            m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"GlossMap"];
            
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
