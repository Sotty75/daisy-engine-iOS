//
//  DSTestShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 1/11/13.
//  Copyright (c) 2013 Sotty Systems. All rights reserved.
//

#import "DSTestShader.h"

@implementation DSTestShader


- (id) init
{
    if (self = [super init])
    {
        m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"Test"];
        m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"Test"];
        
        [self createProgram];
    }
    
    return self;
}

- (void) dealloc
{
    [m_vertexShader release];
    [m_fragmentShader release];
    
    [super dealloc];
}

@end
