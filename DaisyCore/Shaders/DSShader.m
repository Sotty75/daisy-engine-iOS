//
//  DSShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/4/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSShader.h"

@implementation DSShader

- (id) init
{
    if (self = [super init])
    {
        m_program = NULL;
        m_shaderConstants = nil;
    }
    
    return self;
}

- (DSShaderType) getShaderType
{
    return DS_ST_UNDEFINED;
}

#pragma mark -
#pragma mark Shader Program Setter/Getter
- (void) setProgram:(const char**)program { return; }
- (const char*) getProgram { return NULL; }

#pragma mark -
#pragma mark Shader Constants Management Methods
- (void) addConstant:(DSShaderConstant*)constant { return; }
- (DSShaderConstant*) getConstantAtIndex:(int)index { return nil; }
- (int) getConstantQuantity{ return -1; };

@end
