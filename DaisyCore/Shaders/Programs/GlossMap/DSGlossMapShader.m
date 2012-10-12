//
//  DSGlossMapShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlossMapShader.h"

@implementation DSGlossMapShader

- (id) init
{
    if (self = [super init])
    {
        m_vertexShader = [[DSVertexShader alloc] initWithProgram:@"GlossMap"];
        m_fragmentShader = [[DSFragmentShader alloc] initWithProgram:@"GlossMap"];
        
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
