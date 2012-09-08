//
//  DSShader.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/4/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSObject.h"
#import "DSShaderConstant.h"

typedef enum tag_DSShaderType
{
    DS_ST_VERTEX_SHADER,
    DS_ST_FRAGMENT_SHADER,
    DS_ST_QUANTITY,
    DS_ST_UNDEFINED
}
DSShaderType;

@interface DSShader : DSObject
{
    const char* m_program;
    NSMutableArray* m_shaderConstants;
    
}

- (DSShaderType) getShaderType;

// Shader Program Getter/Setter
- (void) setProgram:(const char**)program;
- (const char*) getProgram;

// Shader Constants Management Methods
- (int) getConstantQuantity;
- (DSShaderConstant*) getConstantAtIndex:(int)index;
- (void) addConstant:(DSShaderConstant*)constant;


@end
