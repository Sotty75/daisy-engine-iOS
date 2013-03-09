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
@synthesize ProgramName = m_programName;

#pragma mark -
#pragma mark Initialization Methods

- (id) init
{
    if (self = [super init])
    {
        m_redundantCallsFilter = [DSRedundantCallsFilter getInstance];
    }
    
    return self;
}

- (id) initWithVertexShader:(DSVertexShader*)vs andFragmentShader:(DSFragmentShader*)fs
{
    if (self = [super init])
    {
        m_redundantCallsFilter = [DSRedundantCallsFilter getInstance];
        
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
        NSLog(@"Error Linking Shader: %@", m_programName);
        NSLog(@"--------------------------");

        GLchar messages[256];
        glGetProgramInfoLog(m_programHandle, sizeof(messages), 0, &messages[0]);
        NSLog(@"%s", messages);
        exit(1);
    }
    
    //...make the current program active
    [m_redundantCallsFilter bindProgram:m_programHandle];
    
    //...bind inputs to shader attributes
    m_attributes.VertexPosition = glGetAttribLocation(m_programHandle, "VertexPosition");
    m_attributes.VertexNormal = glGetAttribLocation(m_programHandle, "VertexNormal");
    m_attributes.VertexColor    = glGetAttribLocation(m_programHandle, "VertexColor");
    m_attributes.VertexTextureUVs = glGetAttribLocation(m_programHandle, "VertexTextureUVs");
    m_attributes.VertexTangent = glGetAttribLocation(m_programHandle, "VertexTangent");
    
    //...bind uniforms to shader attributes
    m_uniforms.LightsEnabled = glGetUniformLocation(m_programHandle, "IsLightingEnabled");
    m_uniforms.TexturesEnabled = glGetUniformLocation(m_programHandle, "IsTextureEnabled");
    m_uniforms.ShadowsEnabled = glGetUniformLocation(m_programHandle, "IsShadowEnabled");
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
    m_uniforms.LightVector = glGetUniformLocation(m_programHandle, "LightVector");
    m_uniforms.EyeVector = glGetUniformLocation(m_programHandle, "EyeVector");
    m_uniforms.Transparency = glGetUniformLocation(m_programHandle, "Alpha");
    m_uniforms.AlternateModelView = glGetUniformLocation(m_programHandle, "AlternateModelView");
    m_uniforms.AlternateProjection = glGetUniformLocation(m_programHandle, "AlternateProjection");
    m_uniforms.NearPlane = glGetUniformLocation(m_programHandle, "NearPlane");
    m_uniforms.FarPlane = glGetUniformLocation(m_programHandle, "FarPlane");
    m_uniforms.BiasMatrix = glGetUniformLocation(m_programHandle, "BiasMatrix");
    
    //...bind texture samplers
    Textures[0] = glGetUniformLocation(m_programHandle, "Sampler0");
    Textures[1] = glGetUniformLocation(m_programHandle, "Sampler1");
    Textures[2] = glGetUniformLocation(m_programHandle, "Sampler2");
    Textures[3] = glGetUniformLocation(m_programHandle, "Sampler3");
    Textures[4] = glGetUniformLocation(m_programHandle, "Sampler4");
    Textures[5] = glGetUniformLocation(m_programHandle, "Sampler5");
    Textures[6] = glGetUniformLocation(m_programHandle, "Sampler6");
    Textures[7] = glGetUniformLocation(m_programHandle, "Sampler7");
}

- (void) enable
{
    [m_redundantCallsFilter bindProgram:m_programHandle];
}

@end
