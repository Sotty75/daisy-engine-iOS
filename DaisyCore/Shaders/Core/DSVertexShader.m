//
//  DSVertexShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/4/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSVertexShader.h"
#import "DSShaderReader.h"

@implementation DSVertexShader

#pragma mark -
#pragma mark Initialization / Release Methods

- (id) initWithProgram:(NSString*)programName
{
    if (self = [super init])
    {
        m_shaderType = DS_ST_VERTEX_SHADER;
        m_shaderName = [NSString stringWithFormat:@"%@ - vertex", programName];
        
        DSShaderReader* reader = [[DSShaderReader alloc] init];
        m_shaderSource = [reader GetVertexShaderFromFile:programName];
        [self buildShaderFromSource:&m_shaderSource];
        [reader release];
    }
    
    return self;
}

@end
