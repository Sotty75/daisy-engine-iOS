//
//  DSShaderManager.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/9/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <GLKit/GLKit.h>
#import "DSShaderReader.h"
#import "DSProgramShader.h"
/*
typedef struct tag_DSUniformHandles
{
    GLboolean LightsEnabled;
    GLuint ModelView;
    GLuint Projection;
    GLuint NormalMatrix;
    GLuint LightPosition;
    GLuint TextureTransform;
}
DSUniformHandles;

typedef struct tag_DSAttributeHandles
{
    GLint VertexPosition;
    GLint VertexNormal;
    GLint VertexTextureUVs;
    GLint MaterialAmbientColor;
    GLint MaterialDiffuseColor;
    GLint MaterialEmissiveColor;
    GLint MaterialSpecularColor;
    GLint MaterialShininess;
}
DSAttributeHandles;
*/
@interface DSShaderManager : NSObject
{
    DSShaderReader *m_shaderReader;
    
    GLuint m_simpleProgram;
    DSAttributeHandles m_attributes;
    DSUniformHandles m_uniforms;
}

@property (nonatomic, assign) DSAttributeHandles Attributes;
@property (nonatomic, assign) DSUniformHandles Uniforms;

// Singleton Instance
+ (DSShaderManager *) getInstance;

- (void) createWithVertexShader:(NSString*)vShader andFragmentShader:(NSString*)fShader;
- (GLuint) buildProgramWithVertexShader:(const char*)vShader andFragmentShader:(const char*)fShader;
- (GLuint) buildShaderOfType:(GLenum)shaderType fromSource:(const char*)source;

//...set methods
- (void) setBulkAttributes:(DSAttributeHandles)newAttributes;
- (void) setBulkUniforms:(DSUniformHandles)newUniforms;

@end



