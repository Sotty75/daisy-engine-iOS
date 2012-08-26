//
//  DSShaderManager.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/9/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSShaderManager.h"

@implementation DSShaderManager

@synthesize Attributes = m_attributes;
@synthesize Uniforms = m_uniforms;

#pragma mark -
#pragma mark Shaders program build methods

- (GLuint) buildProgramWithVertexShader:(const char*)vShader andFragmentShader:(const char*)fShader
{
    GLuint vertexShader = [self buildShaderOfType:GL_VERTEX_SHADER fromSource:vShader];
    GLuint fragmentShader = [self buildShaderOfType:GL_FRAGMENT_SHADER fromSource:fShader];
    
    GLuint programHandle = glCreateProgram();
    glAttachShader(programHandle, vertexShader);
    glAttachShader(programHandle, fragmentShader);
    glLinkProgram(programHandle);
    
    GLint linkSuccess;
    glGetProgramiv(programHandle, GL_LINK_STATUS, &linkSuccess);
    if (linkSuccess == GL_FALSE)
    {
        GLchar messages[256];
        glGetProgramInfoLog(programHandle, sizeof(messages), 0, &messages[0]);
        NSLog(@"%s", messages);
        exit(1);
    }
    
    return programHandle;
}

- (GLuint) buildShaderOfType:(GLenum)shaderType fromSource:(const char*)source
{
    GLuint shaderHandle = glCreateShader(shaderType);
    glShaderSource(shaderHandle, 1, &source, 0);
    glCompileShader(shaderHandle);
    
    GLint compileSuccess;
    glGetShaderiv(shaderHandle, GL_COMPILE_STATUS, &compileSuccess);
    
    if (compileSuccess == GL_FALSE)
    {
        GLchar messages[256];
        glGetShaderInfoLog(shaderHandle, sizeof(messages), 0, &messages[0]);
        NSLog(@"%s", messages);
        exit(1);
    }
    
    return shaderHandle;
}


#pragma mark -
#pragma mark Singleton Instance Management

static DSShaderManager *instance = nil;

+ (DSShaderManager*) getInstance 
{
	@synchronized (self) 
    {
		if (instance == nil) 
        {
			instance = [[self alloc] init];
		}
	}
	
	return instance;
}

+ (id) allocWithZone:(NSZone *)zone 
{
	@synchronized(self) 
    {
		if (instance == nil)
        {
			instance = [super allocWithZone:zone];
			return instance;
		}
	}
	return nil;
}

- (id) init 
{
	@synchronized(self) 
	{
		if ((self = [super init])) 
		{
                m_shaderReader = [[DSShaderReader alloc] init];
        }
        
        return self;
    }
}

- (void) createWithVertexShader:(NSString*)vShader andFragmentShader:(NSString*)fShader
{
    //...read the shader files and put them into a string
    const char* VertexShader = [m_shaderReader GetVertexShaderFromFile:vShader];
    const char* FragmentShader = [m_shaderReader GetFragmentShaderFromFile:fShader];
    
    //...compile the shaders and link them to the shader program
    //a shader program is a collection of shaders
    m_simpleProgram = [self buildProgramWithVertexShader:VertexShader andFragmentShader:FragmentShader];
    
    //...make out compile shader program the current used program during the rendering
    glUseProgram(m_simpleProgram);
    
    //...extract handles to attributes and uniforms
    m_attributes.VertexPosition = glGetAttribLocation(m_simpleProgram, "VertexPosition");
    m_attributes.VertexNormal = glGetAttribLocation(m_simpleProgram, "VertexNormal");
    m_attributes.VertexTextureUVs = glGetAttribLocation(m_simpleProgram, "VertexTextureUVs");
    m_attributes.MaterialAmbientColor = glGetAttribLocation(m_simpleProgram, "MaterialAmbientColor");
    m_attributes.MaterialDiffuseColor = glGetAttribLocation(m_simpleProgram, "MaterialDiffuseColor");
    m_attributes.MaterialSpecularColor = glGetAttribLocation(m_simpleProgram, "MaterialSpecularColor");
    m_attributes.MaterialEmissiveColor = glGetAttribLocation(m_simpleProgram, "MaterialEmissiveColor");
    m_attributes.MaterialShininess = glGetAttribLocation(m_simpleProgram, "MaterialShininess");
    
    m_uniforms.IsLightingEnabled = glGetUniformLocation(m_simpleProgram, "IsLightingEnabled");
    m_uniforms.Projection = glGetUniformLocation(m_simpleProgram, "Projection");
    m_uniforms.ModelView = glGetUniformLocation(m_simpleProgram, "ModelView");
    m_uniforms.NormalMatrix = glGetUniformLocation(m_simpleProgram, "NormalMatrix");
    m_uniforms.LightPosition = glGetUniformLocation(m_simpleProgram, "LightPosition");
    m_uniforms.TextureTransform = glGetUniformLocation(m_simpleProgram, "TextureModifier");
     
}

- (void) setBulkAttributes:(DSAttributeHandles)newAttributes
{
    @synchronized(self) 
	{
        m_attributes.VertexPosition = newAttributes.VertexPosition;
        m_attributes.VertexNormal = newAttributes.VertexNormal;
        m_attributes.VertexTextureUVs = newAttributes.VertexTextureUVs;
        m_attributes.MaterialAmbientColor = newAttributes.MaterialAmbientColor;
        m_attributes.MaterialDiffuseColor = newAttributes.MaterialDiffuseColor;
        m_attributes.MaterialShininess = newAttributes.MaterialShininess;
        m_attributes.MaterialSpecularColor = newAttributes.MaterialSpecularColor;
        m_attributes.MaterialEmissiveColor = newAttributes.MaterialEmissiveColor;
    }
}

- (void) setBulkUniforms:(DSUniformHandles)newUniforms
{
    @synchronized(self) 
	{
        m_uniforms.IsLightingEnabled = newUniforms.IsLightingEnabled;
        m_uniforms.LightPosition = newUniforms.LightPosition;
        m_uniforms.ModelView = newUniforms.ModelView;
        m_uniforms.NormalMatrix = newUniforms.NormalMatrix;
        m_uniforms.Projection = newUniforms.Projection;
        m_uniforms.TextureTransform = newUniforms.TextureTransform;
    }
}

- (id) copyWithZone:(NSZone *)zone 
{
	return self;
}

- (id) retain 
{
	return self;
}

- (oneway void) release 
{
    return;
}

- (id) autorelease 
{
	return self;
}

- (NSUInteger) retainCount 
{
	return NSUIntegerMax;
}

@end
