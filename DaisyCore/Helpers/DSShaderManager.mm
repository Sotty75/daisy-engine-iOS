//
//  DSShaderManager.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/9/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSShaderManager.h"

@implementation DSShaderManager

@synthesize m_attributes;
@synthesize m_uniforms;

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
    const char* VertexShader = [m_shaderReader GetShaderFromFile:vShader];
    const char* FragmentShader = [m_shaderReader GetShaderFromFile:fShader];
    
    //...compile the shaders and link them to the shader program
    //a shader program is a collection of shaders
    m_simpleProgram = [self buildProgramWithVertexShader:VertexShader andFragmentShader:FragmentShader];
    
    //...make out compile shader program the current used program during the rendering
    glUseProgram(m_simpleProgram);
    
    //...extract handles to attributes and uniforms
    m_attributes.Position = glGetAttribLocation(m_simpleProgram, "Position");
    m_attributes.Normal = glGetAttribLocation(m_simpleProgram, "Normal");
    m_attributes.Ambient = glGetAttribLocation(m_simpleProgram, "AmbientMaterial");
    m_attributes.Diffuse = glGetAttribLocation(m_simpleProgram, "DiffuseMaterial");
    m_attributes.Specular = glGetAttribLocation(m_simpleProgram, "SpecularMaterial");
    m_attributes.Shininess = glGetAttribLocation(m_simpleProgram, "Shininess");
    m_attributes.TextureCoord = glGetAttribLocation(m_simpleProgram, "TextureCoord");
    m_uniforms.Projection = glGetUniformLocation(m_simpleProgram, "Projection");
    m_uniforms.ModelView = glGetUniformLocation(m_simpleProgram, "ModelView");
    m_uniforms.NormalMatrix = glGetUniformLocation(m_simpleProgram, "NormalMatrix");
    m_uniforms.LightPosition = glGetUniformLocation(m_simpleProgram, "LightPosition");
    m_uniforms.TextureTransform = glGetUniformLocation(m_simpleProgram, "TextureModifier");
     
     //...setup some default material parameters
     glVertexAttrib3f(m_attributes.Ambient, 0.07f, 0.07f, 1.0f);
     glVertexAttrib3f(m_attributes.Specular, 0.8, 0.8, 1.0);
     glVertexAttrib1f(m_attributes.Shininess, 160);
}

- (void) setBulkAttributes:(DSAttributeHandles)newAttributes
{
    @synchronized(self) 
	{
        m_attributes.Ambient = newAttributes.Ambient;
        m_attributes.Diffuse = newAttributes.Diffuse;
        m_attributes.Normal = newAttributes.Normal;
        m_attributes.Position = newAttributes.Position;
        m_attributes.Shininess = newAttributes.Shininess;
        m_attributes.Specular = newAttributes.Specular;
    }
}

- (void) setBulkUniforms:(DSUniformHandles)newUniforms
{
    @synchronized(self) 
	{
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
