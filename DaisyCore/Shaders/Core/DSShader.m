//
//  DSShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/4/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSShader.h"

@implementation DSShader

@synthesize Handle = m_shaderHandle;
@synthesize Type = m_shaderType;

#pragma mark -
#pragma mark Initialization / Release Methods

- (id) init
{
    if (self = [super init])
    {
        m_shaderHandle = 0;
        m_shaderSource = NULL;
        m_shaderType = DS_ST_UNDEFINED;
    }
    
    return self;
}

- (id) initWithProgram:(NSString*)programName
{
    if (self = [super init])
    {
        m_shaderHandle = 0;
        m_shaderSource = NULL;
        m_shaderType = DS_ST_UNDEFINED;
    }
    
    return self;
}

- (void) buildShaderFromSource:(const char**)sourceCode
{
    if (m_shaderType == DS_ST_VERTEX_SHADER)
    {
        m_shaderHandle = glCreateShader(GL_VERTEX_SHADER);
    }
    else if (m_shaderType == DS_ST_FRAGMENT_SHADER)
    {
        m_shaderHandle = glCreateShader(GL_FRAGMENT_SHADER);
    }
    else
    {
        return;
    }
    
    glShaderSource(m_shaderHandle, 1, sourceCode, 0);
    glCompileShader(m_shaderHandle);
    
    GLint compileSuccess;
    glGetShaderiv(m_shaderHandle, GL_COMPILE_STATUS, &compileSuccess);
    
    if (compileSuccess == GL_FALSE)
    {
        NSLog(@"Error Compiling Shader: %@", m_shaderName);
        NSLog(@"--------------------------");
        GLchar messages[256];
        glGetShaderInfoLog(m_shaderHandle, sizeof(messages), 0, &messages[0]);
        NSLog(@"%s", messages);
        exit(1);
    }
    
    return;
}

#pragma mark -
#pragma mark Setter / Getter Methods

- (DSShaderType) getShaderType
{
    return m_shaderType;
}


@end
