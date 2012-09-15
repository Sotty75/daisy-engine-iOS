//
//  DSShaderProgram.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/9/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSProgramShader.h"

@implementation DSProgramShader

@synthesize VertexShader = m_vertexShader;
@synthesize FragmentShader = m_fragmentShader;
@synthesize Handle = m_programHandle;
@synthesize Attributes = m_attributes;
@synthesize Uniforms = m_uniforms;

#pragma mark -
#pragma mark Initailization Methods

- (id) initWithVertexShader:(DSVertexShader*)vs andFragmentShader:(DSFragmentShader*)fs
{
    if (self = [super init])
    {
        m_vertexShader = vs;
        m_fragmentShader = fs;
        
        [self createProgram];
    }
    
    return self;
}

- (void) createProgram
{
    m_programHandle = glCreateProgram();
    
    glAttachShader(m_programHandle, m_vertexShader.Handle);
    glAttachShader(m_programHandle, m_fragmentShader.Handle);
    glLinkProgram(m_programHandle);
    
    GLint linkSuccess;
    glGetProgramiv(m_programHandle, GL_LINK_STATUS, &linkSuccess);
    if (linkSuccess == GL_FALSE)
    {
        GLchar messages[256];
        glGetProgramInfoLog(m_programHandle, sizeof(messages), 0, &messages[0]);
        NSLog(@"%s", messages);
        exit(1);
    }
    
    //...make the current program active
    glUseProgram(m_programHandle);
    
    //...bind inputs to shader attributes
    m_attributes.VertexPosition = glGetAttribLocation(m_programHandle, "VertexPosition");
    m_attributes.VertexNormal = glGetAttribLocation(m_programHandle, "VertexNormal");
    m_attributes.VertexTextureUVs = glGetAttribLocation(m_programHandle, "VertexTextureUVs");
    
    //...bind uniforms to shader attributes
    m_uniforms.LightsEnabled = glGetUniformLocation(m_programHandle, "IsLightingEnabled");
    m_uniforms.Projection = glGetUniformLocation(m_programHandle, "Projection");
    m_uniforms.ModelView = glGetUniformLocation(m_programHandle, "ModelView");
    m_uniforms.NormalMatrix = glGetUniformLocation(m_programHandle, "NormalMatrix");
    m_uniforms.LightPosition = glGetUniformLocation(m_programHandle, "LightPosition");
    m_uniforms.TextureTransform = glGetUniformLocation(m_programHandle, "TextureModifier");
    m_uniforms.MaterialAmbientColor = glGetUniformLocation(m_programHandle, "MaterialAmbientColor");
    m_uniforms.MaterialDiffuseColor = glGetUniformLocation(m_programHandle, "MaterialDiffuseColor");
    m_uniforms.MaterialSpecularColor = glGetUniformLocation(m_programHandle, "MaterialSpecularColor");
    m_uniforms.MaterialEmissiveColor = glGetUniformLocation(m_programHandle, "MaterialEmissiveColor");
    m_uniforms.MaterialShininess = glGetUniformLocation(m_programHandle, "MaterialShininess");
}

@end
