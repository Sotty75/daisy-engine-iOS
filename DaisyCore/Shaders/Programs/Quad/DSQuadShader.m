//
//  DSGlossMapShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSQuadShader.h"

@implementation DSQuadShader

- (id) init
{
    if (self = [super init])
    {
        m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"Quad"];
        m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"Quad"];
        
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
