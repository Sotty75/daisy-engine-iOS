//
//  DSRedundantCallsFilter.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 2/18/13.
//  Copyright (c) 2013 Sotty Systems. All rights reserved.
//

#import "DSObject.h"

typedef struct tag_uniformMatrix4f
{
    GLuint Location;
    GLsizei Count;
    GLboolean Transpose;
    GLfloat *array;
}
DSUniformMatrix4f;

typedef struct tag_uniformMatrix3f
{
    GLuint Location;
    GLsizei Count;
    GLboolean Transpose;
    GLfloat *array;
    
}
DSUniformMatrix3f;

typedef struct tag_uniformMatrix2f
{
    GLuint Location;
    GLsizei Count;
    GLboolean Transpose;
    GLfloat *array;
    
}
DSUniformMatrix2f;

typedef struct tag_uniform1i
{
    GLuint Location;
    GLfloat Value;
}
DSUniform1i;


typedef struct tag_uniform1f
{
    GLuint Location;
    GLfloat V0;
}
DSUniform1f;

typedef struct tag_uniform2f
{
    GLuint Location;
    GLfloat V0;
    GLfloat V1;
}
DSUniform2f;

typedef struct tag_uniform3f
{
    GLuint Location;
    GLfloat V0;
    GLfloat V1;
    GLfloat V2;
}
DSUniform3f;


typedef struct tag_depthBuffer
{
    GLclampf Value;
}
DSDepthBuffer;

typedef struct tag_colorBuffer
{
    GLclampf Red;
    GLclampf Green;
    GLclampf Blue;
    GLclampf Alpha;
}
DSColorBuffer;

@interface DSRedundantCallsFilter : DSObject
{
    GLuint m_boundProgram;
    GLuint m_boundArrayBuffer;
    GLuint m_boundElementArrayBuffer;
    GLuint m_boundVAO;
    GLint m_boundTexture;
    DSDepthBuffer m_depthBuffer;
    DSColorBuffer m_onScreenBuffer;
    DSColorBuffer m_offScreenBuffer;
    GLint m_isDepthBufferClear;
    GLint m_isColorBufferClear;
    GLboolean m_isBlendEnabled;
    GLboolean m_isDepthTestEnabled;
    GLboolean m_isCullFaceEnabled;
    GLboolean m_depthMaskValue;
    GLenum m_depthMaskFunction;
    GLenum m_blendSource;
    GLenum m_blendDest;
    GLenum m_frontFaceOrder;
    GLenum m_cullFaceMode;
    GLenum m_activeTexture;
    GLint m_viewPortX, m_viewPortY, m_viewPortWidth, m_viewPortHeight;
    
    // Uniforms
    GLint m_uniformMatrix2fArraySize;
    DSUniformMatrix2f **m_uniformMatrix2fArray;
    GLint m_uniformMatrix3fArraySize;
    DSUniformMatrix3f **m_uniformMatrix3fArray;
    GLint m_uniformMatrix4fArraySize;
    DSUniformMatrix4f **m_uniformMatrix4fArray;
    GLint m_uniform1fArraySize;
    DSUniform1f **m_uniform1fArray;
    GLint m_uniform2fArraySize;
    DSUniform2f **m_uniform2fArray;
    GLint m_uniform3fArraySize;
    DSUniform3f **m_uniform3fArray;
    GLint m_uniform1iArraySize;
    DSUniform1i **m_uniform1iArray;

}

// Singleton Instance
+ (DSRedundantCallsFilter *) getInstance;


// OpenGL Objects Binding
- (void) bindProgram:(GLuint)program;
- (void) bindArrayBuffer:(GLuint)value;
- (void) bindElementArrayBuffer:(GLuint)value;
- (void) bindVertexArrayObject:(GLuint)vao;
- (void) bindTexture:(GLint)texture;

// Uniforms
- (void) updateUniform1i:(GLint)location withV0:(GLint)value;
- (void) updateUniform1f:(GLint)location withV0:(GLfloat)v0;
- (void) updateUniform2f:(GLint)location withV0:(GLfloat)v0 withV1:(GLfloat)v1;
- (void) updateUniform3f:(GLint)location withV0:(GLfloat)v0 withV1:(GLfloat)v1 withV2:(GLfloat)v2;
- (void) updateUniformMatrix2f:(GLint)location withCount:(GLsizei) count useTranspose:(GLboolean)transpose withValues:(GLfloat*)values;
- (void) updateUniformMatrix3f:(GLint)location withCount:(GLsizei) count useTranspose:(GLboolean)transpose withValues:(GLfloat*)values;
- (void) updateUniformMatrix4f:(GLint)location withCount:(GLsizei) count useTranspose:(GLboolean)transpose withValues:(GLfloat*)values;

// Buffers
- (void) clearDepthBufferWithValue:(GLclampf)value;
- (void) clearOnScreenBufferWithRed:(GLclampf)r withGreen:(GLclampf)g withBlue:(GLclampf)b withAlpha:(GLclampf)a;
- (void) clearOffScreenBufferWithRed:(GLclampf)r withGreen:(GLclampf)g withBlue:(GLclampf)b withAlpha:(GLclampf)a;

// Pipeline status
- (void) enableBlend;
- (void) disableBlend;
- (void) enableDepthMask;
- (void) disableDepthMask;
- (void) enableCullFace;
- (void) disableCullFace;
- (void) updateDepthMaskWithValue:(GLboolean)value;
- (void) updateDepthMaskFunction:(GLenum)value;
- (void) updateBlendFunctionWithSource:(GLenum)src withDest:(GLenum)dest;
- (void) updateCullFace:(GLenum)value;
- (void) updateFrontFace:(GLenum)value;
- (void) updateActiveTexture:(GLenum)value;
- (void) updateViewPortWithX:(GLint)x withY:(GLint)y withWidth:(GLint)w withHeight:(GLint)h;

// Helper
- (DSUniform1i *) getUniform1iForLocation:(GLint)location;
- (DSUniform1f *) getUniform1fForLocation:(GLint)location;
- (DSUniform2f *) getUniform2fForLocation:(GLint)location;
- (DSUniform3f *) getUniform3fForLocation:(GLint)location;
- (DSUniformMatrix2f *) getUniformMatrix2fForLocation:(GLint)location;
- (DSUniformMatrix3f *) getUniformMatrix3fForLocation:(GLint)location;
- (DSUniformMatrix4f *) getUniformMatrix4fForLocation:(GLint)location;
@end


