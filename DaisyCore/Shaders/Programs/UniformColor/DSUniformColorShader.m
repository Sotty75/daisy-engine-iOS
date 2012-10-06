//
//  DSVertexLightingShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSUniformColorShader.h"

@implementation DSUniformColorShader

- (id) init
{
    if (self = [super init])
    {
        m_programName = @"UniformColor";
        m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"UniformColor"];
        m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"UniformColor"];
        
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
