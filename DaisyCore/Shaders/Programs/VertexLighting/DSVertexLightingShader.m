//
//  DSVertexLightingShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSVertexLightingShader.h"

@implementation DSVertexLightingShader

- (id) init
{
    if (self = [super init])
    {
        m_programName = @"VertexLighting";
        m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"VertexLighting"];
        m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"VertexLighting"];
        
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
