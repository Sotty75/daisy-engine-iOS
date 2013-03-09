//
//  DSOpenGLES2Renderer.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 7/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSOpenGLES2Renderer.h"
#import "DSCamera_New.h"
#import "DSLight.h"
#import "DSGeometry.h"
#import "DSZBufferState.h"
#import "DSAlphaState.h"
#import "DSMaterialState.h"
#import "DSFogState.h"
#import "DSCullState.h"
#import "DSShadingState.h"
#import "DSTriMEsh.h"
#import "DSGlobalSettings.h"
#import "DSEffectTypes.h"

@implementation DSOpenGLES2Renderer

- (id) init
{
    if (self = [super init])
    {
        m_maxLights = 8;
        glGetIntegerv(GL_MAX_COMBINED_TEXTURE_IMAGE_UNITS, &m_maxTextures);
        
        m_matrixStack = [[DSStack alloc] init];
        m_currentTransform = [[DSTransform alloc] initWithIdentityMatrix];
        m_useGlobalEffectCamera = NO;
        m_useGlobalEffectShader = NO;
    }
    
    return self;
}


- (void) createRendererForContext:(EAGLContext *)context fromDrawable:(CAEAGLLayer*) eaglLayer
{
    //...base class data initialization
    [super createRendererForContext:context fromDrawable:eaglLayer];
    
    //...generate the render buffer and the frame buffer
    glGenFramebuffers(1, &m_frameBuffer);
    glBindFramebuffer(GL_FRAMEBUFFER, m_frameBuffer);
    
    //...bind framebuffer and renderbuffer, in order to modify/consume it by forthcoming operations
    glGenRenderbuffers(1, &m_colorRenderBuffer);
    glBindRenderbuffer(GL_RENDERBUFFER, m_colorRenderBuffer);
    [context renderbufferStorage:GL_RENDERBUFFER fromDrawable:eaglLayer];
    
    //...attach our color buffer to the frame buffer
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, m_colorRenderBuffer);
    
    // ...get width and height of the color buffer
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_WIDTH, &m_width);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_HEIGHT, &m_height);
    
    //...create the depth/stencil combined buffer
    glGenRenderbuffers(1, &m_depthstencilRenderBuffer);
    glBindRenderbuffer(GL_RENDERBUFFER, m_depthstencilRenderBuffer);
        
    //...attach the depth and stencile buffer to the frame buffer
    glRenderbufferStorage(GL_RENDERBUFFER, GL_DEPTH24_STENCIL8_OES, m_width, m_height);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, m_depthstencilRenderBuffer);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_STENCIL_ATTACHMENT, GL_RENDERBUFFER, m_depthstencilRenderBuffer);
    
    //...create the multisampling buffer
    glGenFramebuffers(1, &m_sampleBuffer);
    glBindFramebuffer(GL_FRAMEBUFFER, m_sampleBuffer);
    
    glGenRenderbuffers(1, &m_sampleColorRenderBuffer);
    glBindRenderbuffer(GL_RENDERBUFFER, m_sampleColorRenderBuffer);
    glRenderbufferStorageMultisampleAPPLE(GL_RENDERBUFFER, 4, GL_RGBA8_OES, m_width, m_height);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, m_sampleColorRenderBuffer);
    
    glGenRenderbuffers(1, &m_sampleDepthRenderBuffer);
    glBindRenderbuffer(GL_RENDERBUFFER, m_sampleDepthRenderBuffer);
    glRenderbufferStorageMultisampleAPPLE(GL_RENDERBUFFER, 4, GL_DEPTH_COMPONENT16, m_width, m_height);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, m_sampleDepthRenderBuffer);
    
    if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE)
        NSLog(@"Failed to make complete framebuffer object %x", glCheckFramebufferStatus(GL_FRAMEBUFFER));
        
    //...create buffers for off-screen rendering support
    glGenFramebuffers(1, &m_offScreenFrameBuffer);
    glBindFramebuffer(GL_FRAMEBUFFER, m_offScreenFrameBuffer);
    
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    GLuint texSize = settings.RenderTextureWidth;

    //...offscreen color rendering texture setup
    glGenTextures(1, &m_colorTextureBufferName);
    [m_redundantCallsFilter bindTexture:m_colorTextureBufferName];
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, texSize, texSize, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        
    //...offscreen depth rendering texture setup
    glGenTextures(1, &m_depthTextureBufferName);
    [m_redundantCallsFilter bindTexture:m_depthTextureBufferName];
    glTexImage2D(GL_TEXTURE_2D, 0, GL_DEPTH_COMPONENT, texSize, texSize, 0, GL_DEPTH_COMPONENT, GL_UNSIGNED_SHORT, NULL);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

    // Bind the shadowmap framebuffer and set the color/depth textures as render targets

    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_TEXTURE_2D, m_depthTextureBufferName, 0);
    
    // Create DSTexture entities for the color texture buffer object
    m_offscreenColorTexture = [[DSTexture alloc] init];
    m_offscreenColorTexture->m_textureWidth = texSize;
    m_offscreenColorTexture->m_textureHeight = texSize;
    m_offscreenColorTexture->m_textureBufferName = m_colorTextureBufferName;
    m_offscreenColorTexture.IsTextureBuffered = YES;
    
    // Create DSTexture entities for the depth texture buffer object
    m_offscreenDepthTexture = [[DSTexture alloc] init];
    m_offscreenDepthTexture->m_textureWidth = texSize;
    m_offscreenDepthTexture->m_textureHeight = texSize;
    m_offscreenDepthTexture->m_textureBufferName = m_depthTextureBufferName;
    m_offscreenDepthTexture.IsTextureBuffered = YES;

    GLenum status = glCheckFramebufferStatus(GL_FRAMEBUFFER) ;
    if(status != GL_FRAMEBUFFER_COMPLETE)
    {
        NSLog(@"failed to make complete framebuffer object %x", status);
    }
    
    //...rebind the color buffer as current render buffer (it was replaced by the depth buffer
    glBindFramebuffer(GL_FRAMEBUFFER, m_frameBuffer);
    glBindRenderbuffer(GL_RENDERBUFFER, m_colorRenderBuffer);
    
    [self clearAllRenderBuffers];
    
    return;
}

//...target buffers management
- (void) enableResolveBuffer
{
    glBindFramebuffer(GL_FRAMEBUFFER, m_frameBuffer);
    return;
}

- (void) enableOnScreenBuffer
{
    glBindFramebuffer(GL_FRAMEBUFFER, m_sampleBuffer);
    return;
}

- (void) enableOffScreenBuffer
{
    glBindFramebuffer(GL_FRAMEBUFFER, m_offScreenFrameBuffer);
    return;
}

#pragma mark -
#pragma mark OpenGL Geometry Caching Methods
- (void) cachePrimitive
{
    // ...if (is caching enabled) check for geometry in cache
    // if not present, load geometry in cache
    
    GLuint bufferingMode;
    
    if (m_geometry.IsCachingStatic)
    {
        bufferingMode = GL_STATIC_DRAW;
    }
    else
    {
        bufferingMode = GL_DYNAMIC_DRAW;
    }
    
    // Interleaved Array Caching logic
    glGenBuffers(1, &(m_geometry->m_interleavedArrayVBO));
    [m_redundantCallsFilter bindArrayBuffer:m_geometry->m_interleavedArrayVBO];
    glBufferData(GL_ARRAY_BUFFER, m_geometry.InterleavedArraySizeInFloats * sizeof(GLfloat), &(m_geometry->m_interleavedArray[0]), bufferingMode);
    
    // Indexes Array Caching logic
    glGenBuffers(1, &(m_geometry->m_indexesArrayVBO));
    [m_redundantCallsFilter bindElementArrayBuffer:m_geometry->m_indexesArrayVBO];
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, m_geometry.IndexesCount * sizeof(GLuint), &(m_geometry->m_indexesArray[0]), bufferingMode);
    
    return;
}

- (void) cacheVertexArrayInfo
{
    int geometryEffectCount = [self.EffectsList count];
    
    // for each effect applied to this geometry, generate the correct VAO
    // VAOs are stored in a dictionary and accessed by shader name
    for (int i = 0; i < geometryEffectCount; ++i)
    {
        GLuint vertexArrayObject;
        DSProgramShader *shader = ((DSEffect*)self.EffectsList.Data[i]).Shader;
        
        // Create and bind the vertex array object
        glGenVertexArraysOES(1,  &vertexArrayObject);
        [m_redundantCallsFilter bindVertexArrayObject:vertexArrayObject];
        
        // Configure the attributes in the VAO
        
        // Bind Vertex Position Info
        [m_redundantCallsFilter bindArrayBuffer:m_geometry->m_interleavedArrayVBO];
        glVertexAttribPointer(shader.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, m_geometry.Stride, 0);
        glEnableVertexAttribArray(shader.Attributes.VertexPosition);
        
        // Bind Vertex Normals Info
        if (m_geometry.GeometryFormat != DS_GEOMETRYFORMAT_V3)
        {
            if (shader.Attributes.VertexNormal != -1)
            {
                const GLvoid* normalOffset = (const GLvoid*)(m_geometry.Offsets.NormalOffset);
                glVertexAttribPointer(shader.Attributes.VertexNormal, 3, GL_FLOAT, GL_FALSE, m_geometry.Stride, normalOffset);
                glEnableVertexAttribArray(shader.Attributes.VertexNormal);
            }
        }
        
        // Bind Vertex Tangents Info
        
        // Bind Vertex Colors Info
        if (m_localEffect->m_colorRGBAs != NULL)
        {
            if (shader.Attributes.VertexColor != -1)
            {
                const GLvoid* colorOffset = (const GLvoid*)(m_geometry.Offsets.ColorOffset);
                glVertexAttribPointer(shader.Attributes.VertexColor, 4, GL_FLOAT, GL_FALSE, m_geometry.Stride, colorOffset);
                glEnableVertexAttribArray(shader.Attributes.VertexColor);
            }
        }
        else if (m_localEffect->m_colorRGBAs != NULL)
        {
            if (shader.Attributes.VertexColor != -1)
            {
                const GLvoid* colorOffset = (const GLvoid*)(m_geometry.Offsets.ColorOffset);
                glVertexAttribPointer(shader.Attributes.VertexColor, 3, GL_FLOAT, GL_FALSE, m_geometry.Stride, colorOffset);
                glEnableVertexAttribArray(shader.Attributes.VertexColor);
            }
        }
        
        // Binding Texture Coordinates Info
        if (m_geometry.GeometryFormat > DS_GEOMETRYFORMAT_V3_N3_RGBA4)
        {
            int maxTexUnits = m_geometry.GeometryFormat - DS_GEOMETRYFORMAT_V3_N3_RGBA4;
            
            for (int texUnit = 0; texUnit < maxTexUnits; ++texUnit)
            {
                if ([m_geometry hasUVsForUnit:texUnit])
                {
                    if (shader.Attributes.VertexTangent != -1)
                    {
                        const GLvoid* tangentOffset = (const GLvoid*)(m_geometry.Offsets.TangentOffset[texUnit]);
                        glVertexAttribPointer(shader.Attributes.VertexTangent, 4, GL_FLOAT, GL_FALSE, m_geometry.Stride, tangentOffset);
                        glEnableVertexAttribArray(shader.Attributes.VertexTangent);
                    }

                    if (shader.Attributes.VertexTextureUVs != -1)
                    {
                        const GLvoid* textureOffset = (const GLvoid*)(m_geometry.Offsets.TextureOffset[texUnit]);
                        glVertexAttribPointer(shader.Attributes.VertexTextureUVs, 2, GL_FLOAT, GL_FALSE, m_geometry.Stride, textureOffset);
                        glEnableVertexAttribArray(shader.Attributes.VertexTextureUVs);
                    }
                }
            }
        }
        
        // Save the boxed VAO in a hash table local to the geometry
        NSNumber *boxedVAO = [NSNumber numberWithInt:vertexArrayObject];
        [m_geometry.VAOs setObject:boxedVAO forKey:shader.ProgramName];
        
        [m_redundantCallsFilter bindArrayBuffer:0];
        [m_redundantCallsFilter bindVertexArrayObject:0];
    }
    
    return;
}


- (void) cacheColors
{
    if (m_localEffect->m_colorRGBAs != NULL || m_localEffect->m_colorRGBAs != NULL)
    {
        glGenBuffers(1, &(m_localEffect->m_colorsArrayVBO));
        [m_redundantCallsFilter bindArrayBuffer:m_localEffect->m_colorsArrayVBO];
        
        if (m_localEffect->m_colorRGBAs != NULL)
            glBufferData(GL_ARRAY_BUFFER,
                         m_localEffect.ColorsArraySize * sizeof(GLfloat),
                         &(m_localEffect->m_colorRGBAs[0]), GL_DYNAMIC_DRAW);
        else
            glBufferData(GL_ARRAY_BUFFER,
                         m_localEffect.ColorsArraySize * sizeof(GLfloat),
                         &(m_localEffect->m_colorRGBs[0]), GL_DYNAMIC_DRAW);
    }
    
    return;
}

- (void) cacheTexture:(DSTexture*)texture forUnit:(int)texUnit
{    
    if (texture.IsTextureBuffered == NO)
    {
        texture.IsTextureBuffered = YES;
        
        glGenTextures(1, &(texture->m_textureBufferName));
        [m_redundantCallsFilter updateActiveTexture:(GL_TEXTURE0 + texUnit)];
        [m_redundantCallsFilter bindTexture:texture->m_textureBufferName];
        
        if (texture.IsTextureCompressed)
        {
            int width = texture->m_textureWidth;
            int height = texture->m_textureHeight;
            GLvoid *data = texture->m_textureData;
            
            for (int level = 0; width > 0 && height > 0; level++)
            {
                GLsizei size = MAX(32, width * height* texture.BitsPerPixel / 8);
                glCompressedTexImage2D(GL_TEXTURE_2D, level, texture.CompressionFormat, width, height, 0, size, data);
                
                data += size;
                width >>=1;
                height >>=1;
            }
        }   
        else
        {
            glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, texture->m_textureWidth, texture->m_textureHeight, 0, GL_RGBA, GL_UNSIGNED_BYTE, texture->m_textureData);
            glGenerateMipmap(GL_TEXTURE_2D);
        }
    }
    
    return;
}


- (void) cacheDebugInfo
{
    // Cache normals debug info
    glGenBuffers(1, &(m_localEffect->m_normalsDebugArrayVBO));
    [m_redundantCallsFilter bindArrayBuffer:m_localEffect->m_normalsDebugArrayVBO];
    glBufferData(GL_ARRAY_BUFFER, m_localEffect.DebugArraySizeInFloats * sizeof(GLfloat), &(m_localEffect->m_normalsDebugArray[0]), GL_STATIC_DRAW);
    
    // Caching tangents debug info
    glGenBuffers(1, &(m_localEffect->m_tangentsDebugArrayVBO));
    [m_redundantCallsFilter bindArrayBuffer:m_localEffect->m_tangentsDebugArrayVBO];
    glBufferData(GL_ARRAY_BUFFER, m_localEffect.DebugArraySizeInFloats * sizeof(GLfloat), &(m_localEffect->m_tangentsDebugArray[0]), GL_STATIC_DRAW);
    
    // Caching tangents debug info
    glGenBuffers(1, &(m_localEffect->m_binormalDebugArrayVBO));
    [m_redundantCallsFilter bindArrayBuffer:m_localEffect->m_binormalDebugArrayVBO];
    glBufferData(GL_ARRAY_BUFFER, m_localEffect.DebugArraySizeInFloats * sizeof(GLfloat), &(m_localEffect->m_binormalDebugArray[0]), GL_STATIC_DRAW);

}

#pragma mark -
#pragma mark OpenGL Buffers Clear/Present Methods
//...full window buffer operations
- (void) clearColorRenderBuffer
{
    [self enableOffScreenBuffer];
    [m_redundantCallsFilter clearOffScreenBufferWithRed:m_backgroundColor.r
                                              withGreen:m_backgroundColor.g
                                               withBlue:m_backgroundColor.b
                                              withAlpha:m_backgroundColor.a];
    glClear(GL_COLOR_BUFFER_BIT);

    [self enableOnScreenBuffer];
    [m_redundantCallsFilter clearOnScreenBufferWithRed:m_backgroundColor.r
                                              withGreen:m_backgroundColor.g
                                               withBlue:m_backgroundColor.b
                                              withAlpha:m_backgroundColor.a];

    glClear(GL_COLOR_BUFFER_BIT);

    return;
}

- (void) clearDepthRenderBuffer
{
    [self enableOffScreenBuffer];
    [m_redundantCallsFilter clearDepthBufferWithValue:1.0];
    glClear(GL_DEPTH_BUFFER_BIT);

    [self enableOnScreenBuffer];
    [m_redundantCallsFilter clearDepthBufferWithValue:1.0];
    glClear(GL_DEPTH_BUFFER_BIT);    
    
    return;
}

- (void) clearStencilRenderBuffer
{
    [self enableOffScreenBuffer];
    [m_redundantCallsFilter clearOffScreenBufferWithRed:m_backgroundColor.r
                                              withGreen:m_backgroundColor.g
                                               withBlue:m_backgroundColor.b
                                              withAlpha:m_backgroundColor.a];

    glClear(GL_STENCIL_BUFFER_BIT);

    [self enableOnScreenBuffer];
    [m_redundantCallsFilter clearOnScreenBufferWithRed:m_backgroundColor.r
                                              withGreen:m_backgroundColor.g
                                               withBlue:m_backgroundColor.b
                                              withAlpha:m_backgroundColor.a];

    glClear(GL_STENCIL_BUFFER_BIT);
    
    return;
}

- (void) clearAllRenderBuffers
{
    [m_redundantCallsFilter clearDepthBufferWithValue:1.0];
    [m_redundantCallsFilter clearOnScreenBufferWithRed:m_backgroundColor.r
                                              withGreen:m_backgroundColor.g
                                               withBlue:m_backgroundColor.b
                                              withAlpha:m_backgroundColor.a];

    glBindFramebuffer(GL_FRAMEBUFFER, m_offScreenFrameBuffer);
    glClear(GL_DEPTH_BUFFER_BIT);
    
    glBindFramebuffer(GL_FRAMEBUFFER, m_frameBuffer);
    glClear(GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT|GL_STENCIL_BUFFER_BIT);
    
    glBindFramebuffer(GL_FRAMEBUFFER, m_sampleBuffer);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    
    return;
}

- (void) discardAllRenderBuffers
{

    [self enableOffScreenBuffer];
    const GLenum offDiscards[]  = {GL_DEPTH_ATTACHMENT};
    glDiscardFramebufferEXT(GL_FRAMEBUFFER, 1, offDiscards);

    [self enableResolveBuffer];
    glBindFramebuffer(GL_FRAMEBUFFER, m_sampleBuffer);
    const GLenum discards[]  = {GL_COLOR_ATTACHMENT0, GL_DEPTH_ATTACHMENT, GL_STENCIL_ATTACHMENT};
    glDiscardFramebufferEXT(GL_FRAMEBUFFER, 3, discards);
    
    [self enableOnScreenBuffer];
    const GLenum sampleDiscards[]  = {GL_COLOR_ATTACHMENT0, GL_DEPTH_ATTACHMENT};
    glDiscardFramebufferEXT(GL_READ_FRAMEBUFFER_APPLE, 2, sampleDiscards);
    
    return;
}

//...clear the buffer in the specified subwindow
- (void) clearColorRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }
- (void) clearDepthRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }
- (void) clearStencilRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }
- (void) clearAllRenderBuffersAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }

//...present the render buffer in the device display
- (void) presentRenderBuffer
{
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER_APPLE, m_frameBuffer);
    glBindFramebuffer(GL_READ_FRAMEBUFFER_APPLE, m_sampleBuffer);
    glResolveMultisampleFramebufferAPPLE();
    
    return;
}

#pragma mark -
#pragma mark Global States setters
//...global render state setup methods
//...global render state setup methods
- (void) setZBufferState:(DSZBufferState*)state
{
    if (state.Enabled)
    {
        
            [m_redundantCallsFilter enableDepthMask];
            [m_redundantCallsFilter updateDepthMaskWithValue:GL_TRUE];
            
            switch (state.Compare)
            {
                case DS_ZBUFFER_NEVER:
                    [m_redundantCallsFilter updateDepthMaskWithValue:GL_NEVER];
                    break;
                case DS_ZBUFFER_ALWAYS:
                    [m_redundantCallsFilter updateDepthMaskWithValue:GL_ALWAYS];
                    break;
                case DS_ZBUFFER_EQUAL:
                    [m_redundantCallsFilter updateDepthMaskWithValue:GL_EQUAL];
                    break;
                case DS_ZBUFFER_GEQUAL:
                    [m_redundantCallsFilter updateDepthMaskWithValue:GL_GEQUAL];
                    break;
                case DS_ZBUFFER_LEQUAL:
                    [m_redundantCallsFilter updateDepthMaskWithValue:GL_LEQUAL];
                    break;
                case DS_ZBUFFER_GREATER:
                    [m_redundantCallsFilter updateDepthMaskWithValue:GL_GREATER];
                    break;
                case DS_ZBUFFER_LESS:
                    [m_redundantCallsFilter updateDepthMaskWithValue:GL_LESS];
                    break;
                case DS_ZBUFFER_NOTEQUAL:
                    [m_redundantCallsFilter updateDepthMaskWithValue:GL_NOTEQUAL];
                    break;
                default:
                    [m_redundantCallsFilter updateDepthMaskWithValue:GL_ALWAYS];
                    break;
            }
        }
        else
        {
            [m_redundantCallsFilter disableDepthMask];
            [m_redundantCallsFilter updateDepthMaskWithValue:GL_FALSE];
        }
    
    
    return;
}


- (void) setAlphaState:(DSAlphaState*)state
{
    if (state.Enabled)
    {
        [m_redundantCallsFilter disableDepthMask];
        
        if (state.AlphaTestEnabled)
        {
            // TODO: GL_ALPHA_TEST function is not available in ES2.0
            // the alpha testing is performed in fragment shader as in the following
            // example taken from the website:
            // http://www.idevgames.com/forums/thread-173.html
            
            /**************************************************
             #ifdef GL_ES
             precision highp float;
             #endif
             
             uniform sampler2D u_tex0;
             uniform bool u_alphatestenable;
             uniform float u_alphatestvalue;
             
             varying vec2 v_texCoord;
             varying vec4 v_color;
             
             
             
             void main()
             {
                vec4 basecolor = texture2D( u_tex0, v_texCoord ) * v_color;
             
                if(u_alphatestenable)
                {
                    if(basecolor.a == 0.0)
                    {
                        discard;
                    }
                }
             
                gl_FragColor = basecolor;
             }
            **************************************************/
        }
        else
        {
            [m_redundantCallsFilter enableBlend];
            GLuint srcFactor, dstFactor;
            
            switch (state.SrcBlend)
            {
                case DS_SBF_ZERO:
                    srcFactor = GL_ZERO;
                    break;
                case DS_SBF_ONE:
                    srcFactor = GL_ONE;
                    break;
                case DS_SBF_SRC_ALPHA:
                    srcFactor = GL_SRC_ALPHA;
                    break;
                case DS_SBF_ONE_MINUS_SRC_ALPHA:
                    srcFactor = GL_ONE_MINUS_SRC_ALPHA;
                    break;
                case DS_SBF_DEST_ALPHA:
                    srcFactor = GL_DST_ALPHA;
                    break;
                case DS_SBF_ONE_MINUS_DEST_ALPHA:
                    srcFactor = GL_ONE_MINUS_DST_ALPHA;
                    break;
                case DS_SBF_SRC_COLOR:
                    srcFactor = GL_SRC_COLOR;
                    break;
                case DS_SBF_DST_COLOR:
                    srcFactor = GL_DST_COLOR;
                    break;
                case DS_SBF_ONE_MINUS_SRC_COLOR:
                    srcFactor = GL_ONE_MINUS_SRC_COLOR;
                    break;
                case DS_SBF_ONE_MINUS_DEST_COLOR:
                    srcFactor = GL_ONE_MINUS_DST_COLOR;
                    break;
                case DS_SBF_ALPHA_SATURATE:
                    srcFactor = GL_SRC_ALPHA_SATURATE;
                    break;
                default:
                    srcFactor = GL_ONE;
                    break;
            }
            
            switch (state.DstBlend)
            {
                case DS_DBF_ZERO:
                    dstFactor = GL_ZERO;
                    break;
                case DS_DBF_ONE:
                    dstFactor = GL_ONE;
                    break;
                case DS_DBF_SRC_ALPHA:
                    dstFactor = GL_SRC_ALPHA;
                    break;
                case DS_DBF_ONE_MINUS_SRC_ALPHA:
                    dstFactor = GL_ONE_MINUS_SRC_ALPHA;
                    break;
                case DS_DBF_DEST_ALPHA:
                    dstFactor = GL_DST_ALPHA;
                    break;
                case DS_DBF_ONE_MINUS_DEST_ALPHA:
                    dstFactor = GL_ONE_MINUS_DST_ALPHA;
                    break;
                case DS_DBF_SRC_COLOR:
                    dstFactor = GL_SRC_COLOR;
                    break;
                case DS_DBF_DST_COLOR:
                    dstFactor = GL_DST_COLOR;
                    break;
                case DS_DBF_ONE_MINUS_SRC_COLOR:
                    dstFactor = GL_ONE_MINUS_SRC_COLOR;
                    break;
                case DS_DBF_ONE_MINUS_DEST_COLOR:
                    dstFactor = GL_ONE_MINUS_DST_COLOR;
                    break;
                default:
                    dstFactor = GL_ONE;
                    break;
            }
            
            [m_redundantCallsFilter updateBlendFunctionWithSource:srcFactor withDest:dstFactor];
        }
        
    }
    else
    {
        [m_redundantCallsFilter disableBlend];
    }
    return;
}

- (void) setMaterialState:(DSMaterialState*)state
{
    [m_redundantCallsFilter updateUniform3f:m_localShader.Uniforms.MaterialAmbientColor
                                     withV0:state.AmbientColor.x
                                     withV1:state.AmbientColor.y
                                     withV2:state.AmbientColor.z];

    [m_redundantCallsFilter updateUniform3f:m_localShader.Uniforms.MaterialSpecularColor
                                     withV0:state.SpecularColor.x
                                     withV1:state.SpecularColor.y
                                     withV2:state.SpecularColor.z];
    
    [m_redundantCallsFilter updateUniform3f:m_localShader.Uniforms.MaterialEmissiveColor
                                     withV0:state.EmissiveColor.x
                                     withV1:state.EmissiveColor.y
                                     withV2:state.EmissiveColor.z];

    [m_redundantCallsFilter updateUniform3f:m_localShader.Uniforms.MaterialDiffuseColor
                                     withV0:state.DiffuseColor.x
                                     withV1:state.DiffuseColor.y
                                     withV2:state.DiffuseColor.z];

    [m_redundantCallsFilter updateUniform1f:m_localShader.Uniforms.MaterialShininess
                                     withV0:state.Shininess];
    
    return;
}
- (void) setFogState:(DSFogState*)state
{
    if (state.Enabled)
    {
        // TODO: fog calculation function is not available in ES2.0
        // the fog implementation can be performed in both the vertex shader or the
        // fragment as in the following example taken from the website:
        // http://www.ozone3d.net/tutorials/glsl_fog/p03.php
        
        /**************************************************
         [Vertex_Shader]
         
         varying float atten;
         varying float fogFactor;
         varying vec3 lightVec, viewVec;
         attribute vec3 tangent;
         
         void main(void)
         {
            gl_Position = ftransform();
            gl_TexCoord[0] = gl_MultiTexCoord0.xy;
         
            vec3 n = normalize(gl_NormalMatrix * gl_Normal);
            vec3 t = normalize(gl_NormalMatrix * tangent);
            vec3 b = cross(n, t);
         
            vec3 vVertex = vec3(gl_ModelViewMatrix * gl_Vertex);
            vec3 vLVec = gl_LightSource[0].position.xyz - vVertex;
         
            atten = 1.0 / (1.0 + 0.00001 * dot(vLVec, vLVec));
         
            vec3 vVec = -vVertex;
            viewVec.x = dot(vVec, t);
            viewVec.y = dot(vVec, b);
            viewVec.z = dot(vVec, n);
         
            lightVec.x = dot(vLVec, t);
            lightVec.y = dot(vLVec, b);
            lightVec.z = dot(vLVec, n);
         
            const float LOG2 = 1.442695;
            gl_FogFragCoord = length(vVertex);
            fogFactor = exp2( -gl_Fog.density *
                gl_Fog.density *
                gl_FogFragCoord *
                gl_FogFragCoord *
                LOG2 );
            fogFactor = clamp(fogFactor, 0.0, 1.0);
         }
         
         [Pixel_Shader]
         
         varying float atten;
         varying float fogFactor;
         varying vec3 lightVec, viewVec;
         uniform sampler2D normalMap;
         uniform sampler2D colorMap;
         uniform sampler2D colorMap2;
         
         void main (void)
         {
            vec3 lVec = normalize(lightVec);
            vec3 vVec = normalize(viewVec);
         
            vec4 base = texture2D(colorMap, gl_TexCoord[0]*2.0);
            vec3 bump = normalize(texture2D(normalMap,
            gl_TexCoord[0]*2.0).xyz*2.0-1.0);
            vec4 base2 = texture2D(colorMap2, gl_TexCoord[0]*4.0);
         
            float diffuse = max( dot(lVec, bump), 0.0 );
            float specular = pow(clamp(dot(reflect(-vVec, bump), lVec), 0.0, 1.0),
            gl_FrontMaterial.shininess );
         
            vec4 vAmbient = gl_FrontLightProduct[0].ambient * base + (base2*0.4);
            vec4 vDiffuse = gl_FrontLightProduct[0].diffuse * diffuse * base;
            vec4 vSpecular = gl_FrontLightProduct[0].specular * specular;
         
            vec4 finalColor = (vAmbient + vDiffuse + vSpecular) * atten;
         
            gl_FragColor = mix(gl_Fog.color, finalColor, fogFactor );
         }
         **************************************************/
    }

    return;
}

- (void) setCullState:(DSCullState*)state
{
    if (state.Enabled)
    {
        [m_redundantCallsFilter enableCullFace];
        
        GLuint frontFace;
        GLuint cullFace;
        
        switch (state.FrontFace)
        {
            case DS_FT_CCW:
                frontFace = GL_CCW;
                break;
            case DS_FT_CW:
                frontFace = GL_CW;
                break;
            default:
                frontFace = GL_CCW;
                break;
        }
        
        switch (state.CullFace)
        {
            case DS_CT_BACK:
                cullFace = GL_BACK;
                break;
            case DS_CT_FRONT:
                cullFace = GL_FRONT;
                break;
            case DS_CT_FRONT_AND_BACK:
                cullFace = GL_FRONT_AND_BACK;
                break;
            default:
                cullFace = GL_BACK;
                break;
        }
        
        [m_redundantCallsFilter updateFrontFace:frontFace];
        [m_redundantCallsFilter updateCullFace:cullFace];
    }
    else
    {
        [m_redundantCallsFilter disableCullFace];
    }
    
    return;
}

- (void) setShadingState:(DSShadingState*)state
{
    /*
    switch (state.Shade)
    {
        // TODO: flat shading calculation function is not available in ES2.0
        // the implementation can be performed in both the vertex shader or the
        // fragment.
    }
    */
    
    return;
}

//...transform setup and renderer methods
- (void) drawDeferred { return; }

// ...executed only if the camera viewport has been updated
- (void) updateViewportTransform
{
    //...apply the camera transformations
    [m_redundantCallsFilter updateViewPortWithX:self.Camera.ViewPortOriginX
                                          withY:self.Camera.ViewPortOriginY
                                      withWidth:self.Camera.ViewPortWidth
                                     withHeight:self.Camera.ViewPortHeight];
    return;
}

// ...executed only if the camera frustum is changed
- (void) updateFrustumTransform
{
    switch (self.Camera.CameraMode)
    {
        case DS_CAMERA_MODE_PERSPECTIVE:
            m_projectionMatrix = GLKMatrix4MakeFrustum(self.Camera.RMin, self.Camera.RMax, self.Camera.UMin, self.Camera.UMax, self.Camera.DMin, self.Camera.DMax);
            break;
        case DS_CAMERA_MODE_ORTHOGRAPHIC:
            m_projectionMatrix = GLKMatrix4MakeOrtho(self.Camera.RMin, self.Camera.RMax, self.Camera.UMin, self.Camera.UMax, self.Camera.DMin, self.Camera.DMax);
            break;
        default:
            m_projectionMatrix = GLKMatrix4MakeFrustum(self.Camera.RMin, self.Camera.RMax, self.Camera.UMin, self.Camera.UMax, self.Camera.DMin, self.Camera.DMax);
            break;
    }
    
    return;
}

// The setupCamera method iniializes the Projection and View transforms used
// for the current geometry rendering.
// For multipass rendering it may be necessary to use different camera setups on the different passes
// This is true for planar reflection, shadow-mapping, environmental mapping
- (void) updateProjectionViewTransform
{
    
    if (m_globalEffect != nil && m_globalEffect.OverrideRendererCamera)
    {
        
        //...apply the global effect viewport transformations
        [m_redundantCallsFilter updateViewPortWithX:m_globalEffect.ViewPortOriginX
                                              withY:m_globalEffect.ViewPortOriginY
                                          withWidth:m_globalEffect.ViewPortWidth
                                         withHeight:m_globalEffect.ViewPortHeight];
        
        // setup the projection matrix as required by the global effects
        [m_redundantCallsFilter updateUniformMatrix4f:m_localShader.Uniforms.Projection
                                            withCount:1
                                         useTranspose:0
                                           withValues:m_globalEffect.ProjectionMatrix.m];

        // Push the global effect view matrix in the model-view matrix stack
        [m_currentTransform initWithTransformation:m_globalEffect.LookAtTransform];
    }
    else
    {
        //...apply the camera transformations
        [m_redundantCallsFilter updateViewPortWithX:self.Camera.ViewPortOriginX
                                              withY:self.Camera.ViewPortOriginY
                                          withWidth:self.Camera.ViewPortWidth
                                         withHeight:self.Camera.ViewPortHeight];
        
        // setup the projection matrix as required by the camera attached to the renderer
        [m_redundantCallsFilter updateUniformMatrix4f:m_localShader.Uniforms.Projection
                                            withCount:1
                                         useTranspose:0
                                           withValues:m_projectionMatrix.m];

        // Push the camera "lookAt" matrix in the model-view matrix stack
        [m_currentTransform makeFromHomogeneousMatrix:m_camera.LookAtMatrix];
    }
    
    return;
}


//...pipeline - pure virtual methods...all stubbed for implementation in derived class...//
- (void) enableLight:(DSLight*)light withId:(int)i
{
    // TODO: light calculation function is not available in ES2.0
    // the implementation can be performed in both the vertex shader or the
    // fragment.
    
    // For the time being we use use just the single light specified in
    // our basic shader.
    
    if (m_localShader != nil)
    {
        GLKMatrix3 transform = GLKMatrix4GetMatrix3([m_currentTransform getHomogeneousMatrix]);
        
        [m_redundantCallsFilter updateUniform1f:m_localShader.Uniforms.LightsEnabled withV0:1.0f];
        glUniform3fv(m_localShader.Uniforms.LightPosition, 1, GLKMatrix3MultiplyVector3(transform, [light getLocation]).v);
        glUniform3fv(m_localShader.Uniforms.LightVector, 1, GLKMatrix3MultiplyVector3(transform, [light getLocation]).v);
    }
    
    return;
}
- (void) disableLight:(DSLight*)light withId:(int)i
{
    // Disable light calculation
    [m_redundantCallsFilter updateUniform1f:m_localShader.Uniforms.LightsEnabled withV0:0.0f];
    
    return;
}

- (void) enableVertices
{
    //...enable the vertex position array of the shader
    glEnableVertexAttribArray(m_localShader.Attributes.VertexPosition);

    //...bind the vertices VBO to the Vertex Position array of the shader
    [m_redundantCallsFilter bindArrayBuffer:m_geometry->m_interleavedArrayVBO];
    glVertexAttribPointer(m_localShader.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, m_geometry.Stride, 0);
    
    return;
}

- (void) disableVertices
{
    glDisableVertexAttribArray(m_localShader.Attributes.VertexPosition);
    return;
}

- (void) enableNormals
{
    if (m_geometry.GeometryFormat != DS_GEOMETRYFORMAT_V3)
    {
        const GLvoid* normalOffset = (const GLvoid*)(m_geometry.Offsets.NormalOffset);
        
        //...enable the vertex position array of the shader
        glEnableVertexAttribArray(m_localShader.Attributes.VertexNormal);
    
        //...bind the vertices VBO to the Vertex Position array of the shader
        [m_redundantCallsFilter bindArrayBuffer:m_geometry->m_interleavedArrayVBO];
        glVertexAttribPointer(m_localShader.Attributes.VertexNormal, 3, GL_FLOAT, GL_FALSE, m_geometry.Stride, normalOffset);
    }
    
    return;
}

- (void) disableNormals
{
    glDisableVertexAttribArray(m_localShader.Attributes.VertexNormal);
    return;
}

#pragma mark -
#pragma mark TODO: Eneble multitexturing in shaders
- (void) enableTangentForUnit:(int)texUnit
{
    const GLvoid* tangentOffset = (const GLvoid*)(m_geometry.Offsets.TangentOffset[texUnit]);
    
    //...enable the vertex position array of the shader
    glEnableVertexAttribArray(m_localShader.Attributes.VertexTangent);
    
    //...bind the vertices VBO to the Vertex Position array of the shader
    [m_redundantCallsFilter bindArrayBuffer:m_geometry->m_interleavedArrayVBO];
    glVertexAttribPointer(m_localShader.Attributes.VertexTangent, 4, GL_FLOAT, GL_FALSE, m_geometry.Stride, tangentOffset);
    
    return;
}

#pragma mark -
#pragma mark TODO: Eneble multitexturing in shaders
- (void) disableTangentForUnit:(int)texUnit
{
    glDisableVertexAttribArray(m_localShader.Attributes.VertexTangent);
}

- (void) enableColorRGBAs
{
    if (m_localEffect->m_colorRGBAs != NULL)
    {
        const GLvoid* colorOffset = (const GLvoid*)(m_geometry.Offsets.ColorOffset);
        
        glEnableVertexAttribArray(m_localShader.Attributes.VertexColor);
        
        [m_redundantCallsFilter bindArrayBuffer:m_geometry->m_interleavedArrayVBO];
        glVertexAttribPointer(m_localShader.Attributes.VertexColor, 4, GL_FLOAT, GL_FALSE, m_geometry.Stride, colorOffset);
    }
    
    return;
}

- (void) enableColorRGBs
{
    
    if (m_localEffect->m_colorRGBAs != NULL)
    {
        const GLvoid* colorOffset = (const GLvoid*)(m_geometry.Offsets.ColorOffset);
        
        glEnableVertexAttribArray(m_localShader.Attributes.VertexColor);
        
        [m_redundantCallsFilter bindArrayBuffer:m_geometry->m_interleavedArrayVBO];
        glVertexAttribPointer(m_localShader.Attributes.VertexColor, 3, GL_FLOAT, GL_FALSE, m_geometry.Stride, colorOffset);
    }
    
    return;
}

- (void) disableColorRGBAs
{
    glDisableVertexAttribArray(m_localShader.Attributes.VertexColor);
    return;
}

- (void) disableColorRGBs
{
    glDisableVertexAttribArray(m_localShader.Attributes.VertexColor);
    return;
}

- (void) enableTexture:(DSTexture*)texture forUnit:(int)texUnit
{
    // If the texture has UVs, we initialize the array with the proper stride
    if ([m_geometry hasUVsForUnit:texUnit])
    {
        const GLvoid* textureOffset = (const GLvoid*)(m_geometry.Offsets.TextureOffset[texUnit]);
        glEnableVertexAttribArray(m_localShader.Attributes.VertexTextureUVs);
        [m_redundantCallsFilter bindArrayBuffer:m_geometry->m_interleavedArrayVBO];
        glVertexAttribPointer(m_localShader.Attributes.VertexTextureUVs, 2, GL_FLOAT, GL_FALSE, m_geometry.Stride, textureOffset);
    }
    
    return;
}

- (void) disableTexture:(DSTexture*)texture forUnit:(int)texUnit
{

    if ([m_geometry hasUVsForUnit:texUnit])
    {
        glDisableVertexAttribArray(m_localShader.Attributes.VertexTextureUVs);
    }
    
    return;
}

- (void) loadTexture:(DSTexture*)texture forUnit:(int)texUnit
{
    [m_redundantCallsFilter updateUniform1f:m_localShader.Uniforms.TexturesEnabled withV0:1.0f];
    [m_redundantCallsFilter updateUniform1f:m_localShader->Textures[texUnit] withV0:texUnit];
    [m_redundantCallsFilter updateActiveTexture:(GL_TEXTURE0 + texUnit)];
    [m_redundantCallsFilter bindTexture:texture->m_textureBufferName];

    [self setTextureParameters:texture];
    [self setTextureEnvironment:texture];

    return;
}

- (void) unloadTexture:(DSTexture*)texture forUnit:(int)texUnit
{
    [m_redundantCallsFilter updateUniform1f:m_localShader.Uniforms.TexturesEnabled withV0:0.0f];
    [m_redundantCallsFilter updateActiveTexture:(GL_TEXTURE0 + texUnit)];
    return;
}


- (void) setWorldTransformation
{
    // ...push current transformation matrix  in order to not
    // overwrite the current world transformation.
    // Then load the world transformation from my geometry
    [m_matrixStack push:m_currentTransform];
    [m_currentTransform product:m_currentTransform by:m_geometry.WorldTransform];

    if (m_localShader != nil)
    {
        if (m_localShader.Uniforms.NormalMatrix != -1)

        [m_redundantCallsFilter updateUniformMatrix3f:m_localShader.Uniforms.NormalMatrix
                                            withCount:1
                                         useTranspose:0
                                           withValues:m_currentTransform.Rotate.m];
        
        [m_redundantCallsFilter updateUniformMatrix4f:m_localShader.Uniforms.ModelView
                                            withCount:1
                                         useTranspose:0
                                           withValues:[m_currentTransform getHomogeneousMatrix].m];

    }
    
    return;
}

- (void) restoreWorldTransformation
{
    [m_currentTransform copyFrom:[m_matrixStack pop]];
    return;
}

- (void) setScreenTransformation
{
    return;
}

- (void) restoreScreenTransformation
{
    return;
}


- (void) enableShader
{
    if (m_geometry.Effect != nil)
    {
        [m_geometry.Effect enableShader];
    }
    
    return;
}

- (void) setTextureUnitEnvironment
{
    glTexParameteri(GL_TEXTURE_2D, GL_GENERATE_MIPMAP, GL_TRUE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_REPEAT);
}

- (void) drawElements
{
    switch (m_geometry.GeometryType)
    {
        case DS_GEOMETRYTYPE_TRIMESH:
            [m_redundantCallsFilter bindElementArrayBuffer:m_geometry->m_indexesArrayVBO];
            glDrawElements(GL_TRIANGLES, m_geometry.IndexesCount, GL_UNSIGNED_INT, 0);
            break;
        case DS_GEOMETRYTYPE_2D_QUAD:
            [m_redundantCallsFilter bindElementArrayBuffer:m_geometry->m_indexesArrayVBO];
            glDrawElements(GL_TRIANGLES, m_geometry.IndexesCount, GL_UNSIGNED_INT, 0);
        default:
            break;
    }
        
    return;
}

#pragma mark -
#pragma mark On After Events Methods

- (void) onBeforeDrawElements
{
    if (m_localEffect != nil && m_localEffect.OnBeforeDrawElementsSelector != NULL)
    {
        [self performSelector:m_localEffect.OnBeforeDrawElementsSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnBeforeDrawElementsSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnBeforeDrawElementsSelector];
    }

    return;
}

- (void) onAfterDrawElements
{
    if (m_localEffect != nil && m_localEffect.OnAfterDrawElementsSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterDrawElementsSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterDrawElementsSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterDrawElementsSelector];
    }
    
    return;
}

- (void) onAfterTexturesEnabled
{
    if (m_localEffect != nil && m_localEffect.OnAfterTexturesEnabledSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterTexturesEnabledSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterTexturesEnabledSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterTexturesEnabledSelector];
    }
    
    return;
}

- (void) onAfterTexturesDisabled
{
    if (m_localEffect != nil && m_localEffect.OnAfterTexturesDisabledSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterTexturesDisabledSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterTexturesDisabledSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterTexturesDisabledSelector];
    }
    
    return;
}

- (void) onAfterLightsEnabled
{
    if (m_localEffect != nil && m_localEffect.OnAfterLightsEnabledSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterLightsEnabledSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterLightsEnabledSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterLightsEnabledSelector];
    }
    
    return;
}

- (void) onAfterLightsDisabled
{
    if (m_localEffect != nil && m_localEffect.OnAfterLightsDisabledSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterLightsDisabledSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterLightsDisabledSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterLightsDisabledSelector];
    }
    
    return;
}

- (void) onAfterVerticesEnabled
{
    if (m_localEffect != nil && m_localEffect.OnAfterVerticesEnabledSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterVerticesEnabledSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterVerticesEnabledSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterVerticesEnabledSelector];
    }
    
    return;
}

- (void) onAfterVerticesDisabled
{
    if (m_localEffect != nil && m_localEffect.OnAfterVerticesDisabledSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterVerticesDisabledSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterVerticesDisabledSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterVerticesDisabledSelector];
    }
    
    return;
}

- (void) onAfterTangentsEnabled
{
    if (m_localEffect != nil && m_localEffect.OnAfterTangentsEnabledSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterTangentsEnabledSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterTangentsEnabledSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterTangentsEnabledSelector];
    }
    
    return;
}

- (void) onAfterTangentsDisabled
{
    if (m_localEffect != nil && m_localEffect.OnAfterTangentsDisabledSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterTangentsDisabledSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterTangentsDisabledSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterTangentsDisabledSelector];
    }
    
    return;
}

- (void) onAfterNormalsEnabled
{
    if (m_localEffect != nil && m_localEffect.OnAfterNormalsEnabledSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterNormalsEnabledSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterNormalsEnabledSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterNormalsEnabledSelector];
    }
    
    return;
}

- (void) onAfterNormalsDisabled
{
    if (m_localEffect != nil && m_localEffect.OnAfterNormalsDisabledSelector != NULL)
    {
        [self performSelector:m_localEffect.OnAfterNormalsDisabledSelector];
    }
    
    if (m_globalEffect != nil && m_globalEffect.OnAfterNormalsDisabledSelector != NULL)
    {
        [self performSelector:m_globalEffect.OnAfterNormalsDisabledSelector];
    }
    
    return;
}

// ...beginScene and endScene can be used to perform operations
// before and after actually rendering the scene
- (BOOL) beginScene
{
    m_isDepthStateSet = NO;
    return YES;
}

- (void) endScene
{
    return;
}


@end
