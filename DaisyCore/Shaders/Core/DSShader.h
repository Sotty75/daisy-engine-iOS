//
//  DSShader.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/4/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSObject.h"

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
    DSShaderType m_shaderType;
    const char* m_shaderSource;
    GLuint m_shaderHandle;
    NSString* m_shaderName;
}

@property (nonatomic, readwrite) GLuint Handle;
@property (nonatomic, readwrite) DSShaderType Type;

// Initialization / Release Methodss

- (id) initWithProgram:(NSString*)programName;
- (void) buildShaderFromSource:(const char**)sourceCode;

// Getter / Setter Methods
- (DSShaderType) getShaderType;


@end
