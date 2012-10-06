//
//  DSFragmentShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/4/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSFragmentShader.h"
#import "DSShaderReader.h"

@implementation DSFragmentShader

#pragma mark -
#pragma mark Initialization / Release Methods

- (id) initWithProgram:(NSString*)programName
{
    if (self = [super init])
    {
        m_shaderType = DS_ST_FRAGMENT_SHADER;
        m_shaderName = [NSString stringWithFormat:@"%@ - fragment", programName];
        
        DSShaderReader* reader = [[DSShaderReader alloc] init];
        m_shaderSource = [reader GetFragmentShaderFromFile:programName];
        [self buildShaderFromSource:&m_shaderSource];
        [reader release];
    }
    
    return self;
}


@end
