//
//  DSFragmentLightingShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSPixelLightingShader.h"

@implementation DSPixelLightingShader

- (id) init
{
    if (self = [super init])
    {
        m_programName = @"PixelLighting";
        m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"PixelLighting"];
        m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"PixelLighting"];
        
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
