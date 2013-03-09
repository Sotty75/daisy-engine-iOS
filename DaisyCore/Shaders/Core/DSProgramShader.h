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
#import "DSRedundantCallsFilter.h"

#define DS_TEXTURE_UNITS 8

typedef struct tag_DSUniformHandles
{
    GLint LightsEnabled;
    GLint TexturesEnabled;
    GLint ShadowsEnabled;
    GLint ModelView;
    GLint Projection;
    GLint NormalMatrix;
    GLint LightPosition;
    GLint TextureTransform;
    GLint MaterialAmbientColor;
    GLint MaterialDiffuseColor;
    GLint MaterialEmissiveColor;
    GLint MaterialSpecularColor;
    GLint MaterialShininess;
    GLint LightVector;
    GLint EyeVector;
    GLint Transparency;
    GLint BiasMatrix;
    GLint AlternateModelView;
    GLint AlternateProjection;
    GLint NearPlane;
    GLint FarPlane;
}
DSUniformHandles;

typedef struct tag_DSAttributeHandles
{
    GLint VertexPosition;
    GLint VertexNormal;
    GLint VertexColor;
    GLint VertexTextureUVs;
    GLint VertexTangent;
}
DSAttributeHandles;

@interface DSProgramShader : DSObject
{
    GLuint m_programHandle;
    NSString *m_programName;
    
    DSRedundantCallsFilter* m_redundantCallsFilter;
    DSVertexShader* m_vertexShader;
    DSFragmentShader* m_fragmentShader;
    DSAttributeHandles m_attributes;
    DSUniformHandles m_uniforms;
    
@public
    GLint Textures[DS_TEXTURE_UNITS];
}

@property (nonatomic, strong) NSString *ProgramName;
@property (nonatomic, readwrite) GLuint Handle;
@property (nonatomic, readwrite) DSAttributeHandles Attributes;
@property (nonatomic, readwrite) DSUniformHandles Uniforms;
@property (nonatomic, strong) DSVertexShader* VertexShader;
@property (nonatomic, strong) DSFragmentShader* FragmentShader;

// Initialization / Release Methods
- (id) initWithVertexShader:(DSVertexShader*)vs andFragmentShader:(DSFragmentShader*)fs;
- (void) createProgram;
- (void) enable;

@end
