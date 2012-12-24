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
#import "DSBumpMapEffect.h"
#import "DSDebugEffect.h"
#import "DS2DQuad.h"

@implementation DSOpenGLES2Renderer

- (id) init
{
    if (self = [super init])
    {
        m_maxLights = 8;
        glGetIntegerv(GL_MAX_COMBINED_TEXTURE_IMAGE_UNITS, &m_maxTextures);
        
        m_matrixStack = [[DSStack alloc] init];
        m_currentTransform = [[DSTransform alloc] initWithIdentityMatrix];
    }
    
    return self;
}

- (void) dealloc
{
    [m_matrixStack release];
    [m_currentTransform release];
    
    [super dealloc];
}

- (void) createRendererForContext:(EAGLContext *)context fromDrawable:(CAEAGLLayer*) eaglLayer
{
    //...base class data initialization
    [super createRendererForContext:context fromDrawable:eaglLayer];
    
    //...generate the render buffer and the frame buffer
    glGenRenderbuffers(1, &m_colorRenderBuffer);
    glGenFramebuffers(1, &m_frameBuffer);
    
    //...bind framebuffer and renderbuffer, in order to modify/consume it by forthcoming operations
    glBindRenderbuffer(GL_RENDERBUFFER, m_colorRenderBuffer); 
    glBindFramebuffer(GL_FRAMEBUFFER, m_frameBuffer); 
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
    
    //...rebind the color buffer as current render buffer (it was replaced by the depth buffer
    glBindRenderbuffer(GL_RENDERBUFFER, m_colorRenderBuffer);
    
    //...Normalization Cube Map
    // [self calculateNormalizationCubeMap];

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
    glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
    glBufferData(GL_ARRAY_BUFFER, m_geometry.InterleavedArraySizeInFloats * sizeof(GLfloat), &(m_geometry->m_interleavedArray[0]), bufferingMode);
    
    // Indexes Array Caching logic
    glGenBuffers(1, &(m_geometry->m_indexesArrayVBO));
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, m_geometry->m_indexesArrayVBO);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, m_geometry.IndexesCount * sizeof(GLuint), &(m_geometry->m_indexesArray[0]), bufferingMode);
    
    return;
}


- (void) cacheColors
{
    if (m_localEffect->m_colorRGBAs != NULL || m_localEffect->m_colorRGBAs != NULL)
    {
        glGenBuffers(1, &(m_localEffect->m_colorsArrayVBO));
        glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_colorsArrayVBO);
        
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
    int texUnitId = GL_TEXTURE0 + texUnit;
    
    if (texture.IsTextureBuffered == NO)
    {
        texture.IsTextureBuffered = YES;
        
        glGenTextures(1, &(texture->m_textureBufferName));
        glActiveTexture(texUnitId);
        glBindTexture(GL_TEXTURE_2D, texture->m_textureBufferName);
        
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
    glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_normalsDebugArrayVBO);
    glBufferData(GL_ARRAY_BUFFER, m_localEffect.DebugArraySizeInFloats * sizeof(GLfloat), &(m_localEffect->m_normalsDebugArray[0]), GL_STATIC_DRAW);
    
    // Caching tangents debug info
    glGenBuffers(1, &(m_localEffect->m_tangentsDebugArrayVBO));
    glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_tangentsDebugArrayVBO);
    glBufferData(GL_ARRAY_BUFFER, m_localEffect.DebugArraySizeInFloats * sizeof(GLfloat), &(m_localEffect->m_tangentsDebugArray[0]), GL_STATIC_DRAW);
    
    // Caching tangents debug info
    glGenBuffers(1, &(m_localEffect->m_binormalDebugArrayVBO));
    glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_binormalDebugArrayVBO);
    glBufferData(GL_ARRAY_BUFFER, m_localEffect.DebugArraySizeInFloats * sizeof(GLfloat), &(m_localEffect->m_binormalDebugArray[0]), GL_STATIC_DRAW);

}

#pragma mark -
#pragma mark OpenGL Buffers Clear/Present Methods
//...full window buffer operations
- (void) clearColorRenderBuffer
{
    glClearColor(m_backgroundColor.r, m_backgroundColor.g, m_backgroundColor.b, m_backgroundColor.a);
    glClear(GL_COLOR_BUFFER_BIT);
    
    return;
}

- (void) clearDepthRenderBuffer
{
    glClearColor(m_backgroundColor.r, m_backgroundColor.g, m_backgroundColor.b, m_backgroundColor.a);
    glClear(GL_DEPTH_BUFFER_BIT);
    
    return;
}

- (void) clearStencilRenderBuffer
{
    glClearColor(m_backgroundColor.r, m_backgroundColor.g, m_backgroundColor.b, m_backgroundColor.a);
    glClear(GL_STENCIL_BUFFER_BIT);
    
    return;
}

- (void) clearAllRenderBuffers
{
    glClearColor(m_backgroundColor.r, m_backgroundColor.g, m_backgroundColor.b, m_backgroundColor.a);
    glClear(GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT|GL_STENCIL_BUFFER_BIT);
    
    return;
}

- (void) discardAllRenderBuffers
{
    const GLenum discards[]  = {GL_COLOR_ATTACHMENT0_OES, GL_DEPTH_ATTACHMENT_OES, GL_STENCIL_ATTACHMENT_OES};
    glDiscardFramebufferEXT(GL_FRAMEBUFFER, 3 ,discards);
    
    return;
}

//...clear the buffer in the specified subwindow
- (void) clearColorRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }
- (void) clearDepthRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }
- (void) clearStencilRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }
- (void) clearAllRenderBuffersAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }

//...present the render buffer in the device display
- (void) displayRenderBuffer { return; }

#pragma mark -
#pragma mark Global States setters
//...global render state setup methods
//...global render state setup methods
- (void) setZBufferState:(DSZBufferState*)state
{
    if (state.Enabled)
    {
        glEnable(GL_DEPTH_TEST);
        glDepthMask(GL_TRUE);
        
        switch (state.Compare)
        {
            case DS_ZBUFFER_NEVER:
                glDepthFunc(GL_NEVER);
                break;
            case DS_ZBUFFER_ALWAYS:
                glDepthFunc(GL_ALWAYS);
                break;
            case DS_ZBUFFER_EQUAL:
                glDepthFunc(GL_EQUAL);
                break;
            case DS_ZBUFFER_GEQUAL:
                glDepthFunc(GL_GEQUAL);
                break;
            case DS_ZBUFFER_LEQUAL:
                glDepthFunc(GL_LEQUAL);
                break;
            case DS_ZBUFFER_GREATER:
                glDepthFunc(GL_GREATER);
                break;
            case DS_ZBUFFER_LESS:
                glDepthFunc(GL_LESS);
                break;
            case DS_ZBUFFER_NOTEQUAL:
                glDepthFunc(GL_NOTEQUAL);
                break;
            default:
                glDepthFunc(GL_ALWAYS);
                break;
        }
    }
    else
    {
        glDisable(GL_DEPTH_TEST);
        glDepthMask(GL_FALSE);
    }
    
    return;
}


- (void) setAlphaState:(DSAlphaState*)state
{
    if (state.Enabled)
    {
        glDisable(GL_DEPTH_TEST);
        
        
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
            glEnable(GL_BLEND);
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
            
            glBlendFunc(srcFactor, dstFactor);
        }
        
    }
    else
    {
        glDisable(GL_BLEND);
    }
    return;
}

- (void) setMaterialState:(DSMaterialState*)state
{
    glUniform3f(m_localShader.Uniforms.MaterialAmbientColor, state.AmbientColor.x, state.AmbientColor.y, state.AmbientColor.z);
    glUniform3f(m_localShader.Uniforms.MaterialSpecularColor, state.SpecularColor.x, state.SpecularColor.y, state.SpecularColor.z);
    glUniform3f(m_localShader.Uniforms.MaterialEmissiveColor, state.EmissiveColor.x, state.EmissiveColor.y, state.EmissiveColor.z);
    glUniform3f(m_localShader.Uniforms.MaterialDiffuseColor, state.DiffuseColor.x, state.DiffuseColor.y, state.DiffuseColor.z);
    glUniform1f(m_localShader.Uniforms.MaterialShininess, state.Shininess);
    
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
        glEnable(GL_CULL_FACE);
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
        
        glFrontFace(frontFace);
        glCullFace(cullFace);
    }
    else
    {
        glDisable(GL_CULL_FACE);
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
    glViewport(self.Camera.ViewPortOriginX, self.Camera.ViewPortOriginX, self.Camera.ViewPortWidth, self.Camera.ViewPortHeight);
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

- (void) updateCameraPosition
{
    [m_currentTransform makeFromHomogeneousMatrix:m_camera.LookAtMatrix];
    
    if (m_localShader != nil)
    {
        //...apply the projection transform
        glUniformMatrix4fv(m_localShader.Uniforms.Projection, 1, 0, m_projectionMatrix.m);
        
        //...apply the position/orientation transform
        glUniformMatrix4fv(m_localShader.Uniforms.ModelView, 1, 0, m_camera.LookAtMatrix.m);;
        glUniformMatrix3fv(m_localShader.Uniforms.NormalMatrix, 1, 0, GLKMatrix4GetMatrix3(m_camera.LookAtMatrix).m);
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
        glUniform1i(m_localShader.Uniforms.LightsEnabled, 1);
        glUniform3fv(m_localShader.Uniforms.LightPosition, 1, ([light getLocation]).v);
        glUniform3fv(m_localShader.Uniforms.LightVector, 1, ([light getLocation]).v);

    }
    
    return;
}
- (void) disableLight:(DSLight*)light withId:(int)i
{
    // Disable light calculation
    glUniform1i(m_localShader.Uniforms.LightsEnabled, 0);
    
    return;
}

- (void) enableVertices
{
    //...enable the vertex position array of the shader
    glEnableVertexAttribArray(m_localShader.Attributes.VertexPosition);
    
    //...bind the vertices VBO to the Vertex Position array of the shader
    glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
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
        glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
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
    glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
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
        glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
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
        glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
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
    
    int texUnitId = GL_TEXTURE0 + texUnit;
    const GLvoid* textureOffset = (const GLvoid*)(m_geometry.Offsets.TextureOffset[texUnit]);
    
    glUniform1i(m_localShader.Uniforms.TexturesEnabled, 1);
    glUniform1i(m_localShader->Textures[texUnit], texUnit);
    glEnableVertexAttribArray(m_localShader.Attributes.VertexTextureUVs);

    glActiveTexture(texUnitId);
    glBindTexture(GL_TEXTURE_2D, texture->m_textureBufferName);
    [self setTextureParameters:texture];
    [self setTextureEnvironment:texture];
    glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
    glVertexAttribPointer(m_localShader.Attributes.VertexTextureUVs, 2, GL_FLOAT, GL_FALSE, m_geometry.Stride, textureOffset);
    
    return;

}

- (void) disableTexture:(DSTexture*)texture forUnit:(int)texUnit
{
    glUniform1i(m_localShader.Uniforms.TexturesEnabled, 0);
    glActiveTexture(GL_TEXTURE0 + texUnit);
    glDisableVertexAttribArray(m_localShader.Attributes.VertexTextureUVs);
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
            glUniformMatrix3fv(m_localShader.Uniforms.NormalMatrix, 1, 0, m_currentTransform.Rotate.m);
        
        glUniformMatrix4fv(m_localShader.Uniforms.ModelView, 1, 0, [m_currentTransform getHomogeneousMatrix].m);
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

#pragma mark -
#pragma mark Effects Implementation

// ...draw effects methods - pure virtual
// The effect is performing the following operations
// - enable the bump map shader
// - pass the global state from the geometry (Materials properties...) to the shader
// - pass the vertex array to the shader
// - pass the normals array to the shader
// - pass the world transform and normal matrix to the shader
// - perform the bump map calculation and rendering

- (void) drawElements
{
    switch (m_geometry.GeometryType)
    {
        case DS_GEOMETRYTYPE_TRIMESH:
            glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, m_geometry->m_indexesArrayVBO);
            glDrawElements(GL_TRIANGLES, m_geometry.IndexesCount, GL_UNSIGNED_INT, 0);
            break;
        case DS_GEOMETRYTYPE_2D_QUAD:
            glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, m_geometry->m_indexesArrayVBO);
            glDrawElements(GL_TRIANGLES, m_geometry.IndexesCount, GL_UNSIGNED_INT, 0);
        default:
            break;
    }
    
    return;
}

- (void) drawBumpMap
{
    if ([m_geometry.Lights count] == 0)
        return;
    
    [m_localEffect enableShader];
    
    if (m_allowGlobalState)
        [self setGlobalState:m_geometry.States];
        
    [self enableVertices];
    [self enableNormals];
    [self enableTangents];
    
    if (m_allowWorldTransform)
        [self setWorldTransformation];
    else
        [self setScreenTransformation];

    // Perform Bump Mapping Calculation Using normal map texture texture
    glEnableVertexAttribArray(m_localShader.Attributes.VertexTextureUVs);

    //...enable sampler for texture units
    glUniform1i(m_localShader->Textures[0], 0);
    glUniform1i(m_localShader->Textures[1], 1);
    
    //...activate the normal map texture
    DSTexture *normalMapTexture = [m_localEffect.Textures objectAtIndex:0];
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, normalMapTexture->m_textureBufferName);
    
    //...activate the decal texture
    DSTexture *decalTexture = [m_localEffect.Textures objectAtIndex:1];
    glActiveTexture(GL_TEXTURE1);
    glBindTexture(GL_TEXTURE_2D, decalTexture->m_textureBufferName);
    
    //...set the texture UVs coordinates
    const GLvoid* textureOffset = (const GLvoid*)(m_geometry.Offsets.TextureOffset[0]);
    glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
    glVertexAttribPointer(m_localShader.Attributes.VertexTextureUVs, 2, GL_FLOAT, GL_FALSE, m_geometry.Stride, textureOffset);
    
    //...calculate the object space light and eye vector as it is used by the shader
    bool isInverted;
    GLKMatrix3 inverseModelMatrix = GLKMatrix3Invert([m_geometry.WorldTransform getRotateTransform], &isInverted);

    //...in case worldtransform can't be inverted we skip the algorithm
    if (isInverted)
    {
        GLKVector3 worldSpaceLightLocation = [[m_geometry.Lights objectAtIndex:0] getLocation];
        GLKVector3 worldSpaceEyeVector = [m_camera getLocation];
        
        GLKVector3 objectSpaceLightLocation = GLKMatrix3MultiplyVector3(inverseModelMatrix, worldSpaceLightLocation);
        GLKVector3 objectSpaceEyeVector = GLKMatrix3MultiplyVector3(inverseModelMatrix, worldSpaceEyeVector);

        glUniform3f(m_localShader.Uniforms.LightVector, objectSpaceLightLocation.x, objectSpaceLightLocation.y, objectSpaceLightLocation.z);
        glUniform3f(m_localShader.Uniforms.EyeVector, objectSpaceEyeVector.x, objectSpaceEyeVector.y, objectSpaceEyeVector.z);
    }

    [self drawElements];
        
    if (m_allowWorldTransform)
        [self restoreWorldTransformation];
    else
        [self restoreScreenTransformation];
        
    [self disableTangents];
    [self disableNormals];
    [self disableVertices];
        
    return;
}

- (void) drawDarkMap
{
    [self drawPrimitive];
}

- (void) drawLightMap
{
    [self drawPrimitive];
}


- (void) drawShader
{
    [self drawPrimitive];
}

- (void) drawEnvironmentMap { return; }

- (void) drawGlossMap { return; }

- (void) drawPlanarReflection { return; }

- (void) drawPlanarShadow { return; }

- (void) drawProjectedTexture { return; }

- (void) drawDebugInfo
{
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);

    [m_localEffect enableDebugShader];

    //...apply the projection/modelview transform
    glUniformMatrix4fv(m_localEffect.UniformColorShader.Uniforms.Projection, 1, 0, m_projectionMatrix.m);
    glUniformMatrix4fv(m_localEffect.UniformColorShader.Uniforms.ModelView, 1, 0, [m_currentTransform getHomogeneousMatrix].m);
    
    // pass normals vertices to shader
    glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_normalsDebugArrayVBO);
    glEnableVertexAttribArray(m_localEffect.UniformColorShader.Attributes.VertexPosition);
    glVertexAttribPointer(m_localEffect.UniformColorShader.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, 0, 0);
    // set normals color
    glUniform3f(m_localEffect.UniformColorShader.Uniforms.MaterialDiffuseColor, 1.0, 1.0, 1.0);
    // draw normal lines
    glDrawArrays(GL_LINES, 0, 2*m_geometry.VertexCount - 1);
    
    // pass tangents vertices to shader
    glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_tangentsDebugArrayVBO);
    glEnableVertexAttribArray(m_localEffect.UniformColorShader.Attributes.VertexPosition);
    glVertexAttribPointer(m_localEffect.UniformColorShader.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, 0, 0);
    // set tangents color
    glUniform3f(m_localEffect.UniformColorShader.Uniforms.MaterialDiffuseColor, 0.0, 1.0, 1.0);
    // draw tangents lines
    glDrawArrays(GL_LINES, 0, 2*m_geometry.VertexCount - 1);
    
    
    // pass binormal vertices to shader
    glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_binormalDebugArrayVBO);
    glEnableVertexAttribArray(m_localEffect.UniformColorShader.Attributes.VertexPosition);
    glVertexAttribPointer(m_localEffect.UniformColorShader.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, 0, 0);
    // set binormal color
    glUniform3f(m_localEffect.UniformColorShader.Uniforms.MaterialDiffuseColor, 1.0, 0.0, 1.0);
    // draw binormal lines
    glDrawArrays(GL_LINES, 0, 2*m_geometry.VertexCount - 1);
    
    
    glBindBuffer(GL_ARRAY_BUFFER, 0);
    glDisableVertexAttribArray(m_localEffect.UniformColorShader.Attributes.VertexPosition);

    return;
}

- (void) drawDebugLine:(GLfloat*)array withEffect:(DSEffect *)effect
{    
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);
    glBindBuffer(GL_ARRAY_BUFFER, 0);
    
    m_localEffect = effect;
    m_localShader = m_localEffect.Shader;
    [m_localShader enable];
    
    //...apply the projection/modelview transform
    [self updateCameraPosition];
    glUniformMatrix4fv(m_localEffect.Shader.Uniforms.Projection, 1, 0, m_projectionMatrix.m);
    glUniformMatrix4fv(m_localEffect.Shader.Uniforms.ModelView, 1, 0, [m_currentTransform getHomogeneousMatrix].m);
    
    // enable vertex attribute array in the shader
    glEnableVertexAttribArray(m_localEffect.Shader.Attributes.VertexPosition);
    
    // pass line vertices to shader
    glVertexAttribPointer(m_localEffect.Shader.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, 0, array);
    
    // set line color
    glUniform3f(m_localEffect.Shader.Uniforms.MaterialDiffuseColor, 1.0, 0.0, 0.0);
    
    // draw normal lines
    glDrawArrays(GL_LINES, 0, 2);
    
    // disables the vertex attributes array
    glDisableVertexAttribArray(m_localEffect.UniformColorShader.Attributes.VertexPosition);
    
    return;
}

- (void) drawQuad
{
    glUniform1f(m_localShader.Uniforms.Transparency, ((DS2DQuad*)m_geometry).Alpha);

    if (m_allowGlobalState)
        [self setGlobalState:m_geometry.States];
    
    [self enableVertices];
    
    [self enableTextures];
    
    if (m_allowWorldTransform)
        [self setWorldTransformation];
    else
        [self setScreenTransformation];
        
    [self drawElements];
    
    if (m_allowWorldTransform)
        [self restoreWorldTransformation];
    else
        [self restoreScreenTransformation];
    
    [self disableTextures];
    
    [self disableVertices];
        
    return;
}

#pragma mark -
#pragma mark Helper Functions
- (void) calculateNormalizationCubeMap
{
    glGenTextures(1, &m_normalizationCubeMap);
    glBindTexture(GL_TEXTURE_CUBE_MAP, m_normalizationCubeMap);
    
    // create the normalization cube map
    unsigned char data[32*32*3];
    
    // variables holding some temporary data
    int size=32;
    float offset=0.5f;
    float halfSize=16.0f;
    GLKVector3 tempVector;
    unsigned char * bytePtr;
    
    //positive x
    bytePtr=data;
    for(int j=0; j<size; j++)
    {
        for(int i=0; i<size; i++)
        {
            tempVector.x = halfSize;
            tempVector.y = -(j+offset-halfSize);
            tempVector.z = -(i+offset-halfSize);
            tempVector = GLKVector3Normalize(tempVector);
            
            tempVector = GLKVector3Add(tempVector, GLKVector3Make(1, 1, 1));
            tempVector = GLKVector3MultiplyScalar(tempVector, 0.5);
            
            bytePtr[0]=(unsigned char)(tempVector.x * 255);
            bytePtr[1]=(unsigned char)(tempVector.y * 255);
            bytePtr[2]=(unsigned char)(tempVector.z * 255);
            
            bytePtr+=3;
        }
    }
    
    glTexImage2D(GL_TEXTURE_CUBE_MAP_POSITIVE_X, 0, GL_RGB8_OES,
                 32, 32, 0, GL_RGB, GL_UNSIGNED_BYTE, data);
    
    //negative x
    bytePtr=data;
    
    for(int j=0; j<size; j++)
    {
        for(int i=0; i<size; i++)
        {
            tempVector.x = -halfSize;
            tempVector.y = -(j+offset-halfSize);
            tempVector.z = i+offset-halfSize;
            
            tempVector = GLKVector3Add(tempVector, GLKVector3Make(1, 1, 1));
            tempVector = GLKVector3MultiplyScalar(tempVector, 0.5);
            
            bytePtr[0]=(unsigned char)(tempVector.x * 255);
            bytePtr[1]=(unsigned char)(tempVector.y * 255);
            bytePtr[2]=(unsigned char)(tempVector.z * 255);
            
            bytePtr+=3;
        }
    }
    
    glTexImage2D(GL_TEXTURE_CUBE_MAP_NEGATIVE_X,
                 0, GL_RGB8_OES, 32, 32, 0, GL_RGB, GL_UNSIGNED_BYTE, data);
    
    //positive y
    bytePtr=data;
    
    for(int j=0; j<size; j++)
    {
        for(int i=0; i<size; i++)
        {
            tempVector.x = i+offset-halfSize;
            tempVector.y = halfSize;
            tempVector.z = j+offset-halfSize;
            
            tempVector = GLKVector3Add(tempVector, GLKVector3Make(1, 1, 1));
            tempVector = GLKVector3MultiplyScalar(tempVector, 0.5);
            
            bytePtr[0]=(unsigned char)(tempVector.x * 255);
            bytePtr[1]=(unsigned char)(tempVector.y * 255);
            bytePtr[2]=(unsigned char)(tempVector.z * 255);
            
            bytePtr+=3;
        }
    }
    glTexImage2D(GL_TEXTURE_CUBE_MAP_POSITIVE_Y,
                 0, GL_RGB8_OES, 32, 32, 0, GL_RGB, GL_UNSIGNED_BYTE, data);
    
    //negative y
    bytePtr=data;
    
    for(int j=0; j<size; j++)
    {
        for(int i=0; i<size; i++)
        {
            tempVector.x = i+offset-halfSize;
            tempVector.y = -halfSize;
            tempVector.z = -(j+offset-halfSize);
            
            tempVector = GLKVector3Add(tempVector, GLKVector3Make(1, 1, 1));
            tempVector = GLKVector3MultiplyScalar(tempVector, 0.5);
            
            bytePtr[0]=(unsigned char)(tempVector.x * 255);
            bytePtr[1]=(unsigned char)(tempVector.y * 255);
            bytePtr[2]=(unsigned char)(tempVector.z * 255);
            
            // NSLog(@"Negative Zeta: %hhu %hhu %hhu", bytePtr[0], bytePtr[1], bytePtr[2]);
            
            bytePtr+=3;
        }
    }
    glTexImage2D(GL_TEXTURE_CUBE_MAP_NEGATIVE_Y,
                 0, GL_RGB8_OES, 32, 32, 0, GL_RGB, GL_UNSIGNED_BYTE, data);
    
    //positive z
    bytePtr=data;
    
    for(int j=0; j<size; j++)
    {
        for(int i=0; i<size; i++)
        {
            tempVector.x = i+offset-halfSize;
            tempVector.y = -(j+offset-halfSize);
            tempVector.z = halfSize;
            
            tempVector = GLKVector3Add(tempVector, GLKVector3Make(1, 1, 1));
            tempVector = GLKVector3MultiplyScalar(tempVector, 0.5);
            
            bytePtr[0]=(unsigned char)(tempVector.x * 255);
            bytePtr[1]=(unsigned char)(tempVector.y * 255);
            bytePtr[2]=(unsigned char)(tempVector.z * 255);
            
            // NSLog(@"data %hhu %hhu %hhu", bytePtr[0], bytePtr[1], bytePtr[2]);
            
            bytePtr+=3;
        }
    }
    glTexImage2D(GL_TEXTURE_CUBE_MAP_POSITIVE_Z,
                 0, GL_RGB8_OES, 32, 32, 0, GL_RGB, GL_UNSIGNED_BYTE, data);
    
    //negative z
    bytePtr=data;
    
    for(int j=0; j<size; j++)
    {
        for(int i=0; i<size; i++)
        {
            tempVector.x = -(i+offset-halfSize);
            tempVector.y = -(j+offset-halfSize);
            tempVector.z = -halfSize;
            
            tempVector = GLKVector3Add(tempVector, GLKVector3Make(1, 1, 1));
            tempVector = GLKVector3MultiplyScalar(tempVector, 0.5);
            
            bytePtr[0]=(unsigned char)(tempVector.x * 255);
            bytePtr[1]=(unsigned char)(tempVector.y * 255);
            bytePtr[2]=(unsigned char)(tempVector.z * 255);
            
            bytePtr+=3;
        }
    }
    
    glTexImage2D(GL_TEXTURE_CUBE_MAP_NEGATIVE_Z,
                 0, GL_RGB8_OES, 32, 32, 0, GL_RGB, GL_UNSIGNED_BYTE, data);
    
    
    glTexParameteri(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    
    return;
}

@end
