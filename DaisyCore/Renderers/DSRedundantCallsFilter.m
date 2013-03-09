//
//  DSRedundantCallsFilter.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 2/18/13.
//  Copyright (c) 2013 Sotty Systems. All rights reserved.
//

#import "DSRedundantCallsFilter.h"

@implementation DSRedundantCallsFilter

// Initialize OpenGL state
#pragma mark -
#pragma mark Singleton Instance Management

static DSRedundantCallsFilter *instance = nil;

+ (DSRedundantCallsFilter*) getInstance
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

- (id) copyWithZone:(NSZone *)zone
{
	return self;
}

- (id) init
{
	@synchronized(self)
	{
		if ((self = [super init]))
		{
            m_boundProgram = 9999;
            m_boundArrayBuffer = 9999;
            m_boundElementArrayBuffer = 9999;
            m_boundVAO = 9999;
            m_boundTexture = 9999;
            
            // Uniforms Management Logic
            m_uniform1fArraySize = 0;
            m_uniform1fArray = NULL;
            m_uniform2fArraySize = 0;
            m_uniform2fArray = NULL;
            m_uniform3fArraySize = 0;
            m_uniform3fArray = NULL;

            m_uniformMatrix2fArraySize = 0;
            m_uniformMatrix2fArray = NULL;
            m_uniformMatrix3fArraySize = 0;
            m_uniformMatrix3fArray = NULL;
            m_uniformMatrix4fArraySize = 0;
            m_uniformMatrix4fArray = NULL;
            
            m_onScreenBuffer.Red = 0;
            m_onScreenBuffer.Green = 0;
            m_onScreenBuffer.Blue = 0;
            m_onScreenBuffer.Alpha = 0;
            
            m_offScreenBuffer.Red = 0;
            m_offScreenBuffer.Green = 0;
            m_offScreenBuffer.Blue = 0;
            m_offScreenBuffer.Alpha = 0;
        }
        
        return self;
    }
}


// OpenGL Objects Binding
- (void) bindProgram:(GLuint)program
{
    if (YES)//program != m_boundProgram)
    {
        glUseProgram(program);
        m_boundProgram = program;
    }
    
    return;
}

- (void) bindArrayBuffer:(GLuint)value
{
    if (YES)//value != m_boundArrayBuffer)
    {
        glBindBuffer(GL_ARRAY_BUFFER, value);
        m_boundArrayBuffer = value;
    }
    
    return;
}

- (void) bindElementArrayBuffer:(GLuint)value
{
    if (YES)//value != m_boundElementArrayBuffer)
    {
        glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, value);
        m_boundElementArrayBuffer = value;
    }
    
    return;
}

- (void) bindVertexArrayObject:(GLuint)vao
{
    if (YES)//vao != m_boundVAO)
    {
        glBindVertexArrayOES(vao);
        m_boundVAO = vao;
    }
    
    return;
}

- (void) bindTexture:(GLint)texture
{
    if (YES)//texture != m_boundTexture)
    {
        glBindTexture(GL_TEXTURE_2D, texture);
        m_boundTexture = texture;
    }
    
    return;
}

// Uniforms
- (void) updateUniform1i:(GLint)location withV0:(GLint)value
{
    DSUniform1i *storedUniform = [self getUniform1iForLocation:location];
    
    if (YES)//value != storedUniform->Value)
    {
        storedUniform->Value = value;
        glUniform1i(location, value);
    }
    
    return;
}

- (void) updateUniform1f:(GLint)location withV0:(GLfloat)v0
{
    DSUniform1f *storedUniform = [self getUniform1fForLocation:location];
    
    if (YES)//v0 != storedUniform->V0)
    {
        storedUniform->V0 = v0;
        glUniform1f(location, v0);
    }
    
    return;
}

- (void) updateUniform2f:(GLint)location withV0:(GLfloat)v0 withV1:(GLfloat)v1
{
    DSUniform2f *storedUniform = [self getUniform2fForLocation:location];
    
    if (YES)//v0 != storedUniform->V0 || v1 != storedUniform->V1)
    {
        storedUniform->V0 = v0;
        storedUniform->V1 = v1;
        glUniform2f(location, v0, v1);
    }
    
    return;
}

- (void) updateUniform3f:(GLint)location withV0:(GLfloat)v0 withV1:(GLfloat)v1 withV2:(GLfloat)v2
{
    DSUniform3f *storedUniform = [self getUniform3fForLocation:location];
    
    if (YES)//v0 != storedUniform->V0 || v1 != storedUniform->V1 || v2 != storedUniform->V2)
    {
        storedUniform->V0 = v0;
        storedUniform->V1 = v1;
        storedUniform->V2 = v2;
        glUniform3f(location, v0, v1, v2);
    }
    
    return;
}

- (void) updateUniformMatrix2f:(GLint)location withCount:(GLsizei)count useTranspose:(GLboolean)transpose withValues:(GLfloat*)values;
{
    DSUniformMatrix2f *storedUniform = [self getUniformMatrix2fForLocation:location];
    
    if (YES)//count != storedUniform->Count || transpose!= storedUniform->Transpose ||
        //values[0] != storedUniform->array[0] || values[1] != storedUniform->array[1])
    {
        storedUniform->Count = count;
        storedUniform->Transpose = transpose;
        storedUniform->array[0] = values[0];
        storedUniform->array[1] = values[1];
        
        glUniformMatrix2fv(location, count, transpose, values);
    }
    
    return;
}



- (void) updateUniformMatrix3f:(GLint)location withCount:(GLsizei)count useTranspose:(GLboolean)transpose withValues:(GLfloat*)values;
{
    DSUniformMatrix3f *storedUniform = [self getUniformMatrix3fForLocation:location];
    
    if (YES)//count != storedUniform->Count || transpose!= storedUniform->Transpose ||
        ///values[0] != storedUniform->array[0] || values[1] != storedUniform->array[1] ||
        //values[2] != storedUniform->array[2])
    {
        storedUniform->Count = count;
        storedUniform->Transpose = transpose;
        storedUniform->array[0] = values[0];
        storedUniform->array[1] = values[1];
        storedUniform->array[2] = values[2];
        
        glUniformMatrix3fv(location, count, transpose, values);
    }
    
    return;
}

- (void) updateUniformMatrix4f:(GLint)location withCount:(GLsizei)count useTranspose:(GLboolean)transpose withValues:(GLfloat*)values;
{
    DSUniformMatrix4f *storedUniform = [self getUniformMatrix4fForLocation:location];
    
    if (YES)//count != storedUniform->Count || transpose!= storedUniform->Transpose ||
        //values[0] != storedUniform->array[0] || values[1] != storedUniform->array[1] ||
        //values[2] != storedUniform->array[2] || values[3] != storedUniform->array[3])
    {
        storedUniform->Count = count;
        storedUniform->Transpose = transpose;
        storedUniform->array[0] = values[0];
        storedUniform->array[1] = values[1];
        storedUniform->array[2] = values[2];
        storedUniform->array[3] = values[3];
        
        glUniformMatrix4fv(location, count, transpose, values);
    }
    
    return;
}

// Pipeline status
- (void) enableBlend
{
    if (YES)//m_isBlendEnabled == GL_FALSE)
    {
        glEnable(GL_BLEND);
        m_isBlendEnabled = GL_TRUE;
    }
    
    return;

}

- (void) disableBlend
{
    if (YES)//m_isBlendEnabled == GL_TRUE)
    {
        glDisable(GL_BLEND);
        m_isBlendEnabled = GL_FALSE;
    }
    
    return;

}

- (void) enableCullFace
{
    if (YES)//m_isCullFaceEnabled == GL_FALSE)
    {
        glEnable(GL_CULL_FACE);
        m_isCullFaceEnabled = GL_TRUE;
    }
    
    return;
}

- (void) disableCullFace
{
    if (YES)//m_isCullFaceEnabled == GL_TRUE)
    {
        glDisable(GL_CULL_FACE);
        m_isCullFaceEnabled = GL_FALSE;
    }
    
    return;
}

- (void) enableDepthMask
{
    if (YES)//m_isDepthTestEnabled == GL_FALSE)
    {
        glEnable(GL_DEPTH_TEST);
        m_isDepthTestEnabled = GL_TRUE;
    }
    
    return;
}

- (void) disableDepthMask
{
    if (YES)//m_isDepthTestEnabled == GL_TRUE)
    {
        glDisable(GL_DEPTH_TEST);
        m_isDepthTestEnabled = GL_FALSE;
    }
    
    return;
}

- (void) updateDepthMaskWithValue:(GLboolean)value
{
    if (YES)//value != m_depthMaskValue)
    {
        glDepthMask(value);
        m_depthMaskValue = value;
    }
    
    return;
}

- (void) updateDepthMaskFunction:(GLenum)value
{
    if (YES)//value != m_depthMaskFunction)
    {
        glDepthFunc(value);
        m_depthMaskFunction = value;
    }
    
    return;
}

- (void) updateBlendFunctionWithSource:(GLenum)src withDest:(GLenum)dest
{
    if (YES)//src != m_blendSource || dest != m_blendDest)
    {
        glBlendFunc(src, dest);
        m_blendSource = src;
        m_blendDest = dest;
    }
    return;
}

- (void) updateCullFace:(GLenum)value
{
    if (YES)//value != m_cullFaceMode)
    {
        glCullFace(value);
        m_cullFaceMode = value;
    }
    
    return;
}

- (void) updateFrontFace:(GLenum)value
{
    if (YES)//value != m_frontFaceOrder)
    {
        glFrontFace(value);
        m_frontFaceOrder = value;
    }
    
    return;
}

- (void) updateActiveTexture:(GLenum)value
{
    if (YES)//m_activeTexture != value)
    {
        glActiveTexture(value);
        m_activeTexture = value;
    }
    
    return;
}

- (void) clearDepthBufferWithValue:(GLclampf)value
{
    if (YES)//m_depthBuffer.Value != value)
    {
        glClearDepthf(value);
        m_depthBuffer.Value = value;
    }

    return;
}

- (void) clearOnScreenBufferWithRed:(GLclampf)r withGreen:(GLclampf)g withBlue:(GLclampf)b withAlpha:(GLclampf)a
{
    if (YES)//r != m_onScreenBuffer.Red ||
        //g != m_onScreenBuffer.Green ||
        //b != m_onScreenBuffer.Blue ||
        //a != m_onScreenBuffer.Alpha)
    {
        glClearColor(r, g, b, a);
        m_onScreenBuffer.Red = r;
        m_onScreenBuffer.Green = g;
        m_onScreenBuffer.Blue = b;
        m_onScreenBuffer.Alpha = a;
    }

    return;
}

- (void) clearOffScreenBufferWithRed:(GLclampf)r withGreen:(GLclampf)g withBlue:(GLclampf)b withAlpha:(GLclampf)a
{
    if (YES)//r != m_offScreenBuffer.Red ||
        //g != m_offScreenBuffer.Green ||
        //b != m_offScreenBuffer.Blue ||
        //a != m_offScreenBuffer.Alpha)
    {
        glClearColor(r, g, b, a);
        m_offScreenBuffer.Red = r;
        m_offScreenBuffer.Green = g;
        m_offScreenBuffer.Blue = b;
        m_offScreenBuffer.Alpha = a;
    }
    
    return;
}

- (void) updateViewPortWithX:(GLint)x withY:(GLint)y withWidth:(GLint)w withHeight:(GLint)h
{
    if (YES)//x!=m_viewPortX || y!=m_viewPortY || w!=m_viewPortWidth || h!=m_viewPortHeight)
    {
        glViewport(x, y, w, h);
        
        m_viewPortX = x;
        m_viewPortY = y;
        m_viewPortWidth = w;
        m_viewPortHeight = h;
    }
    
    return;
}

#pragma mark -
#pragma mark Helpers
- (DSUniformMatrix2f *) getUniformMatrix2fForLocation:(GLint)location
{
    
    // check if we have the required unifrom stored in our array
    if (m_uniformMatrix2fArraySize > 0)
    {
        for (int index = 0; index < m_uniformMatrix2fArraySize; ++index)
        {
            if (m_uniformMatrix2fArray[index]->Location == location)
            {
                return m_uniformMatrix2fArray[index];
            }
        }
    }
    
    // We need to add a new item
    ++m_uniformMatrix2fArraySize;
    
    // The uniforms array is empty, doesnt exists so we need to create it
    if (m_uniformMatrix2fArray == NULL)
    {
        m_uniformMatrix2fArray = (DSUniformMatrix2f**)malloc(sizeof(DSUniformMatrix2f*));
    }
    else //the array is present but we need to add a new item
    {
        DSUniformMatrix2f **newArray = (DSUniformMatrix2f**)realloc(m_uniformMatrix2fArray, m_uniformMatrix2fArraySize*sizeof(DSUniformMatrix2f*));
        m_uniformMatrix2fArray = newArray;
    }
    
    // alloc a new uniform data structure and return it to the engine
    m_uniformMatrix2fArray[m_uniformMatrix2fArraySize-1] = (DSUniformMatrix2f*)malloc(sizeof(DSUniformMatrix2f));
    m_uniformMatrix2fArray[m_uniformMatrix2fArraySize-1]->Location = location;
    m_uniformMatrix2fArray[m_uniformMatrix2fArraySize-1]->Count = 0;
    m_uniformMatrix2fArray[m_uniformMatrix2fArraySize-1]->Transpose = GL_FALSE;
    m_uniformMatrix2fArray[m_uniformMatrix2fArraySize-1]->array = (GLfloat*)malloc(2*sizeof(GLfloat));
    
    return m_uniformMatrix2fArray[m_uniformMatrix2fArraySize-1];
}

- (DSUniformMatrix3f *) getUniformMatrix3fForLocation:(GLint)location
{
    
    // check if we have the required unifrom stored in our array
    if (m_uniformMatrix3fArraySize > 0)
    {
        for (int index = 0; index < m_uniformMatrix3fArraySize; ++index)
        {
            if (m_uniformMatrix3fArray[index]->Location == location)
            {
                return m_uniformMatrix3fArray[index];
            }
        }
    }
    
    // We need to add a new item
    ++m_uniformMatrix3fArraySize;
    
    // The uniforms array is empty, doesnt exists so we need to create it
    if (m_uniformMatrix3fArray == NULL)
    {
        m_uniformMatrix3fArray = (DSUniformMatrix3f**)malloc(sizeof(DSUniformMatrix3f*));
    }
    else //the array is present but we need to add a new item
    {
        DSUniformMatrix3f **newArray = (DSUniformMatrix3f**)realloc(m_uniformMatrix3fArray, m_uniformMatrix3fArraySize*sizeof(DSUniformMatrix3f*));
        m_uniformMatrix3fArray = newArray;
    }
    
    // alloc a new uniform data structure and return it to the engine
    m_uniformMatrix3fArray[m_uniformMatrix3fArraySize-1] = (DSUniformMatrix3f*)malloc(sizeof(DSUniformMatrix3f));
    m_uniformMatrix3fArray[m_uniformMatrix3fArraySize-1]->Location = location;
    m_uniformMatrix3fArray[m_uniformMatrix3fArraySize-1]->Count = 0;
    m_uniformMatrix3fArray[m_uniformMatrix3fArraySize-1]->Transpose = GL_FALSE;
    m_uniformMatrix3fArray[m_uniformMatrix3fArraySize-1]->array = (GLfloat*)malloc(3*sizeof(GLfloat));
    
    return m_uniformMatrix3fArray[m_uniformMatrix3fArraySize-1];
}


- (DSUniformMatrix4f *) getUniformMatrix4fForLocation:(GLint)location
{
    
    // check if we have the required unifrom stored in our array
    if (m_uniformMatrix4fArraySize > 0)
    {
        for (int index = 0; index < m_uniformMatrix4fArraySize; ++index)
        {
            if (m_uniformMatrix4fArray[index]->Location == location)
            {
                return m_uniformMatrix4fArray[index];
            }
        }
    }

    // We need to add a new item
    ++m_uniformMatrix4fArraySize;
    
    // The uniforms array is empty, doesnt exists so we need to create it
    if (m_uniformMatrix4fArray == NULL)
    {
        m_uniformMatrix4fArray = (DSUniformMatrix4f**)malloc(sizeof(DSUniformMatrix4f*));
    }
    else //the array is present but we need to add a new item
    {
        DSUniformMatrix4f **newArray = (DSUniformMatrix4f**)realloc(m_uniformMatrix4fArray, m_uniformMatrix4fArraySize*sizeof(DSUniformMatrix4f*));
        m_uniformMatrix4fArray = newArray;
    }
    
    // alloc a new uniform data structure and return it to the engine
    m_uniformMatrix4fArray[m_uniformMatrix4fArraySize-1] = (DSUniformMatrix4f*)malloc(sizeof(DSUniformMatrix4f));
    m_uniformMatrix4fArray[m_uniformMatrix4fArraySize-1]->Location = location;
    m_uniformMatrix4fArray[m_uniformMatrix4fArraySize-1]->Count = 0;
    m_uniformMatrix4fArray[m_uniformMatrix4fArraySize-1]->Transpose = GL_FALSE;
    m_uniformMatrix4fArray[m_uniformMatrix4fArraySize-1]->array = (GLfloat*)malloc(4*sizeof(GLfloat));
                           
    return m_uniformMatrix4fArray[m_uniformMatrix4fArraySize-1];
}

- (DSUniform1i *) getUniform1iForLocation:(GLint)location
{
    // check if we have the required unifrom stored in our array
    if (m_uniform1iArraySize > 0)
    {
        for (int index = 0; index < m_uniform1iArraySize; ++index)
        {
            if (m_uniform1iArray[index]->Location == location)
            {
                return m_uniform1iArray[index];
            }
        }
    }
    
    // We need to add a new item
    ++m_uniform1iArraySize;
    
    // The uniforms array is empty, doesnt exists so we need to create it
    if (m_uniform1iArray == NULL)
    {
        m_uniform1iArray = (DSUniform1i**)malloc(sizeof(DSUniform1i*));
    }
    else //the array is present but we need to add a new item
    {
        DSUniform1i **newArray = (DSUniform1i**)realloc(m_uniform1iArray, m_uniform1iArraySize*sizeof(DSUniform1i*));
        m_uniform1iArray = newArray;
    }
    
    // alloc a new uniform data structure and return it to the engine
    m_uniform1iArray[m_uniform1iArraySize-1] = (DSUniform1i*)malloc(sizeof(DSUniform1i));
    m_uniform1iArray[m_uniform1iArraySize-1]->Location = location;
    m_uniform1iArray[m_uniform1iArraySize-1]->Value = 0;
    
    return m_uniform1iArray[m_uniform1iArraySize-1];

}

- (DSUniform1f *) getUniform1fForLocation:(GLint)location
{
    // check if we have the required unifrom stored in our array
    if (m_uniform1fArraySize > 0)
    {
        for (int index = 0; index < m_uniform1fArraySize; ++index)
        {
            if (m_uniform1fArray[index]->Location == location)
            {
                return m_uniform1fArray[index];
            }
        }
    }
    
    // We need to add a new item
    ++m_uniform1fArraySize;
    
    // The uniforms array is empty, doesnt exists so we need to create it
    if (m_uniform1fArray == NULL)
    {
        m_uniform1fArray = (DSUniform1f**)malloc(sizeof(DSUniform1f*));
    }
    else //the array is present but we need to add a new item
    {
        DSUniform1f **newArray = (DSUniform1f**)realloc(m_uniform1fArray, m_uniform1fArraySize*sizeof(DSUniform1f*));
        m_uniform1fArray = newArray;
    }
    
    // alloc a new uniform data structure and return it to the engine
    m_uniform1fArray[m_uniform1fArraySize-1] = (DSUniform1f*)malloc(sizeof(DSUniform1f));
    m_uniform1fArray[m_uniform1fArraySize-1]->Location = location;
    m_uniform1fArray[m_uniform1fArraySize-1]->V0 = 0;
    
    return m_uniform1fArray[m_uniform1fArraySize-1];
}

- (DSUniform2f *) getUniform2fForLocation:(GLint)location
{
    // check if we have the required unifrom stored in our array
    if (m_uniform2fArraySize > 0)
    {
        for (int index = 0; index < m_uniform2fArraySize; ++index)
        {
            if (m_uniform2fArray[index]->Location == location)
            {
                return m_uniform2fArray[index];
            }
        }
    }
    
    // We need to add a new item
    ++m_uniform2fArraySize;
    
    // The uniforms array is empty, doesnt exists so we need to create it
    if (m_uniform2fArray == NULL)
    {
        m_uniform2fArray = (DSUniform2f**)malloc(sizeof(DSUniform2f*));
    }
    else //the array is present but we need to add a new item
    {
        DSUniform2f **newArray = (DSUniform2f**)realloc(m_uniform2fArray, m_uniform2fArraySize*sizeof(DSUniform2f*));
        m_uniform2fArray = newArray;
    }
    
    // alloc a new uniform data structure and return it to the engine
    m_uniform2fArray[m_uniform2fArraySize-1] = (DSUniform2f*)malloc(sizeof(DSUniform2f));
    m_uniform2fArray[m_uniform2fArraySize-1]->Location = location;
    m_uniform2fArray[m_uniform2fArraySize-1]->V0 = 0;
    m_uniform2fArray[m_uniform2fArraySize-1]->V1 = 0;
    
    return m_uniform2fArray[m_uniform2fArraySize-1];

}

- (DSUniform3f *) getUniform3fForLocation:(GLint)location
{
    // check if we have the required unifrom stored in our array
    if (m_uniform3fArraySize > 0)
    {
        for (int index = 0; index < m_uniform3fArraySize; ++index)
        {
            if (m_uniform3fArray[index]->Location == location)
            {
                return m_uniform3fArray[index];
            }
        }
    }
    
    // We need to add a new item
    ++m_uniform3fArraySize;
    
    // The uniforms array is empty, doesnt exists so we need to create it
    if (m_uniform3fArray == NULL)
    {
        m_uniform3fArray = (DSUniform3f**)malloc(sizeof(DSUniform3f*));
    }
    else //the array is present but we need to add a new item
    {
        DSUniform3f **newArray = (DSUniform3f**)realloc(m_uniform3fArray, m_uniform3fArraySize*sizeof(DSUniform3f*));
        m_uniform3fArray = newArray;
    }
    
    // alloc a new uniform data structure and return it to the engine
    m_uniform3fArray[m_uniform3fArraySize-1] = (DSUniform3f*)malloc(sizeof(DSUniform3f));
    m_uniform3fArray[m_uniform3fArraySize-1]->Location = location;
    m_uniform3fArray[m_uniform3fArraySize-1]->V0 = 0;
    m_uniform3fArray[m_uniform3fArraySize-1]->V1 = 0;
    m_uniform3fArray[m_uniform3fArraySize-1]->V2 = 0;
    
    return m_uniform3fArray[m_uniform3fArraySize-1];

}

@end
