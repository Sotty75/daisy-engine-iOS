//
//  DSShaderProgram.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/9/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSObject.h"
#import "DSVertexShader.h"
#import "DSFragmentShader.h"

typedef struct tag_DSUniformHandles
{
    GLboolean LightsEnabled;
    GLuint ModelView;
    GLuint Projection;
    GLuint NormalMatrix;
    GLuint LightPosition;
    GLuint TextureTransform;
    GLint MaterialAmbientColor;
    GLint MaterialDiffuseColor;
    GLint MaterialEmissiveColor;
    GLint MaterialSpecularColor;
    GLint MaterialShininess;
}
DSUniformHandles;

typedef struct tag_DSAttributeHandles
{
    GLint VertexPosition;
    GLint VertexNormal;
    GLint VertexTextureUVs;
}
DSAttributeHandles;

@interface DSProgramShader : DSObject
{
    DSVertexShader* m_vertexShader;
    DSFragmentShader* m_fragmentShader;
    
    GLuint m_programHandle;
    DSAttributeHandles m_attributes;
    DSUniformHandles m_uniforms;
}

@property (nonatomic, assign) DSAttributeHandles Attributes;
@property (nonatomic, assign) DSUniformHandles Uniforms;
@property (nonatomic, retain) DSVertexShader* VertexShader;
@property (nonatomic, retain) DSFragmentShader* FragmentShader;
@property (nonatomic, readwrite) GLuint Handle;

// Initialization / Release Methods
- (id) initWithVertexShader:(DSVertexShader*)vs andFragmentShader:(DSFragmentShader*)fs;
- (void) createProgram;

@end
