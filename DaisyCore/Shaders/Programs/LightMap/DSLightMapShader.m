//
//  DSBumpMappingShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSLightMapShader.h"

@implementation DSLightMapShader

- (id) init
{
    if (self = [super init])
    {
        m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"LightMap"];
        m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"LightMap"];
        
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
