//
//  DSOpenGLES2Renderer.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 7/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSOpenGLES2Renderer.h"
#import "DSCamera_New.h"
#import "DSLight_New.h"
#import "DSGeometry_New.h"
#import "DSZBufferState.h"
#import "DSAlphaState.h"
#import "DSMaterialState.h"
#import "DSFogState.h"
#import "DSCullState.h"
#import "DSShadingState.h"
#import "DSTriMEsh.h"

@implementation DSOpenGLES2Renderer

- (id) init
{
    if (self = [super init])
    {
        m_maxLights = 8;
        glGetIntegerv(GL_MAX_COMBINED_TEXTURE_IMAGE_UNITS, &m_maxTextures);
        
        m_matrixStack = [[DSStack alloc] init];
        m_currentTransform = [[DSTransformation alloc] initWithIdentityMatrix];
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
    
    
    //...initialize helper objects
    //...shader manager initialization
    m_shaderManager = [DSShaderManager getInstance];
    [m_shaderManager createWithVertexShader:@"PixelLightingVert" andFragmentShader:@"PixelLightingFrag"];
    
    //...Normalization Cube Map
    [self calculateNormalizationCubeMap];

    
    return;
}

#pragma mark -
#pragma mark OpenGL Buffers Clear/Present Methods
//...full window buffer operations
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
    glBindFramebuffer(GL_FRAMEBUFFER, m_frameBuffer);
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
    glVertexAttrib3f(m_shaderManager.Attributes.MaterialAmbientColor,
                     state.AmbientColor.x, state.AmbientColor.y, state.AmbientColor.z);
    glVertexAttrib3f(m_shaderManager.Attributes.MaterialSpecularColor,
                     state.SpecularColor.x, state.SpecularColor.y, state.SpecularColor.z);
    glVertexAttrib3f(m_shaderManager.Attributes.MaterialEmissiveColor,
                     state.EmissiveColor.x, state.EmissiveColor.y, state.EmissiveColor.z);
    glVertexAttrib3f(m_shaderManager.Attributes.MaterialDiffuseColor,
                     state.DiffuseColor.x, state.DiffuseColor.y, state.DiffuseColor.z);
    glVertexAttrib1f(m_shaderManager.Attributes.MaterialShininess, state.Shininess);
    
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
    GLKMatrix4 projection = GLKMatrix4MakeFrustum(self.Camera.RMin, self.Camera.RMax, self.Camera.UMin, self.Camera.UMax, self.Camera.DMin, self.Camera.DMax);
    glUniformMatrix4fv(m_shaderManager.Uniforms.Projection, 1, 0, projection.m);
    
    return;
}

// ...executed only if the camera frustum is changed
- (void) updateCameraPosition
{
    [m_currentTransform makeFromHomogeneousMatrix:m_camera.LookAtMatrix];
    glUniformMatrix4fv(m_shaderManager.Uniforms.ModelView, 1, 0, m_camera.LookAtMatrix.m);;
    glUniformMatrix3fv(m_shaderManager.Uniforms.NormalMatrix, 1, 0, GLKMatrix4GetMatrix3(m_camera.LookAtMatrix).m);
    
    return;
}


//...pipeline - pure virtual methods...all stubbed for implementation in derived class...//
- (void) enableLight:(DSLight_New*)light withId:(int)i
{
    // TODO: light calculation function is not available in ES2.0
    // the implementation can be performed in both the vertex shader or the
    // fragment.
    
    // For the time being we use use just the single light specified in
    // our basic shader.
    
    // Enable light calculation
    glUniform1i(m_shaderManager.Uniforms.IsLightingEnabled, 1);
    
    // Set loght Position
    glUniform3fv(m_shaderManager.Uniforms.LightPosition, 1, ([light getLocation]).v);
    
    return;
}
- (void) disableLight:(DSLight_New*)light withId:(int)i
{
    // Disable light calculation
    glUniform1i(m_shaderManager.Uniforms.IsLightingEnabled, 0);
    
    return;
}

- (void) enableVertices
{
    
    // ...if (is caching enabled) check for geometry in cache
    // if not present, load geometry in cache
    if (m_geometry.IsCachingEnabled)
    {
        if (!m_geometry.IsGeometryCached)
        {
            m_geometry.IsGeometryCached = YES;
            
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
            glBufferData(GL_ARRAY_BUFFER, m_geometry.InterleavedArraySize * sizeof(GLfloat), &(m_geometry->m_interleavedArray[0]), bufferingMode);
            
            // Textures UVs Caching Logic
            if (m_geometry.Effect != NULL)
            {
                // Depending on the effect type
                // we will have different initialization codes
                
                switch (m_geometry.Effect.Type)
                {
                    case DS_EFFECT_TEXTURE:
                        for (int i = 0; i < [m_geometry.Effect.Textures count]; i++)
                        {
                            glGenBuffers(1, &(m_geometry.Effect->m_textureVBOs[i]));
                            glBindBuffer(GL_ARRAY_BUFFER, m_geometry.Effect->m_textureVBOs[i]);
                            GLfloat* textureArrayPointer = [[m_geometry.Effect.TexturesUVs objectAtIndex:i] pointerValue];
                            GLint textureArraySize = [[m_geometry.Effect.TexturesUVsArraySize objectAtIndex:i] intValue];
                            glBufferData(GL_ARRAY_BUFFER, textureArraySize * sizeof(GLfloat), textureArrayPointer, bufferingMode);
                        }
                        break;
                        
                    default:
                        break;
                }
            }
            
            // Indexes Array Caching logic
            glGenBuffers(1, &(m_geometry->m_indexesArrayVBO));
            glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, m_geometry->m_indexesArrayVBO);
            glBufferData(GL_ELEMENT_ARRAY_BUFFER, m_geometry.IndexesArraySize * sizeof(GLuint), &(m_geometry->m_indexesArray[0]), bufferingMode);
            
            // Attached Effect >> Colors Array Caching Logic
            if ((m_localEffect->m_colorRGBAs != NULL) || (m_localEffect->m_colorRGBs != NULL))
            {
                glGenBuffers(1, &(m_localEffect->m_colorsArrayVBO));
                glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_colorsArrayVBO);
                
                if (m_localEffect->m_colorRGBAs != NULL)
                {
                    glBufferData(GL_ARRAY_BUFFER, m_localEffect.ColorsArraySize*sizeof(GLfloat), &m_localEffect->m_colorRGBAs, bufferingMode);
                }
                else
                {
                    glBufferData(GL_ARRAY_BUFFER, m_localEffect.ColorsArraySize*sizeof(GLfloat), &m_localEffect->m_colorRGBs, bufferingMode);
                }
            }
            
            // Attached Effect >> Textures Caching Logic
        }
        else
        {
            glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
            glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, m_geometry->m_indexesArrayVBO);
        }
        glEnableVertexAttribArray(m_shaderManager.Attributes.VertexPosition);
        glVertexAttribPointer(m_shaderManager.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, m_geometry.Stride, 0);
    }
    else
    {
        glEnableVertexAttribArray(m_shaderManager.Attributes.VertexPosition);
        glVertexAttribPointer(m_shaderManager.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, m_geometry.Stride, m_geometry->m_interleavedArray);
    }
    
    return;
}

- (void) disableVertices
{
    glDisableVertexAttribArray(m_shaderManager.Attributes.VertexPosition);
    return;
}

- (void) enableNormals
{
    if (m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VN || m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VNT)
    {
        // not required...
        glEnableVertexAttribArray(m_shaderManager.Attributes.VertexNormal);
        
        if (m_geometry.IsCachingEnabled)
        {
            const GLvoid* normalOffset = (const GLvoid*)(m_geometry.NormalOffset);
            glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
            glVertexAttribPointer(m_shaderManager.Attributes.VertexNormal, 3, GL_FLOAT, GL_FALSE, m_geometry.Stride, normalOffset);
        }
        else
        {
            glVertexAttribPointer(m_shaderManager.Attributes.VertexNormal, 3, GL_FLOAT, GL_FALSE, m_geometry.Stride, (GLvoid*)(&(m_geometry->m_interleavedArray[m_geometry.NormalOffset/sizeof(GLfloat)])));
        }
    }
    
    return;
}

- (void) disableNormals
{
    glDisableVertexAttribArray(m_shaderManager.Attributes.VertexNormal);
    return;
}

- (void) enableColorRGBAs { return; }
- (void) enableColorRGBs { return; }
- (void) disableColorRGBAs { return; }
- (void) disableColorRGBs { return; }

- (void) enableTexture:(DSTexture*)texture forUnit:(int)texUnit
{
    int texUnitId = GL_TEXTURE0 + texUnit;
    
    glEnableVertexAttribArray(m_shaderManager.Attributes.VertexTextureUVs);
    
    if (texture.IsTextureBuffered == NO)
    {
        texture.IsTextureBuffered = YES;
        
        glGenTextures(1, &(texture->m_textureBufferName));
        glActiveTexture(texUnitId);
        glBindTexture(GL_TEXTURE_2D, texture->m_textureBufferName);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, texture->m_textureWidth, texture->m_textureHeight, 0, GL_RGBA, GL_UNSIGNED_BYTE, texture->m_textureData);
        glGenerateMipmap(GL_TEXTURE_2D);
    }
    else
    {
        glActiveTexture(texUnitId);
        glBindTexture(GL_TEXTURE_2D, texture->m_textureBufferName);
    }

    [self setTextureParameters:texture];
    [self setTextureEnvironment:texture];
    
    // Temporary...To be modified when setting separately the
    // texture coordinates array per each texture unit...
    if (m_geometry.IsCachingEnabled)
    {
        glBindBuffer(GL_ARRAY_BUFFER, m_geometry.Effect->m_textureVBOs[texUnit]);
        glVertexAttribPointer(m_shaderManager.Attributes.VertexTextureUVs, 2, GL_FLOAT, GL_FALSE, 0, 0);
    }
    else
    {
        GLfloat* textureArrayPointer = [[m_geometry.Effect.TexturesUVs objectAtIndex:texUnit] pointerValue];
        glVertexAttribPointer(m_shaderManager.Attributes.VertexTextureUVs, 2, GL_FLOAT, GL_FALSE, 0, textureArrayPointer);
    }
    
    return;

}

- (void) disableTexture:(DSTexture*)texture forUnit:(int)texUnit
{
    glActiveTexture(GL_TEXTURE + texUnit);
    glDisableVertexAttribArray(m_shaderManager.Attributes.VertexTextureUVs);
    return;
}

- (void) setWorldTransformation
{
    // ...push current transformation matrix  in order to not
    // overwrite the current world transformation.
    // Then load the world transformation from my geometry
    [m_matrixStack push:m_currentTransform];
    [m_currentTransform product:m_currentTransform by:m_geometry.WorldTransform];

    glUniformMatrix3fv(m_shaderManager.Uniforms.NormalMatrix, 1, 0, m_currentTransform.Rotate.m);
    glUniformMatrix4fv(m_shaderManager.Uniforms.ModelView, 1, 0, [m_currentTransform getHomogeneousMatrix].m);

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

- (void) drawElements
{
    switch (m_geometry.GeometryType)
    {
        case DS_GEOMETRYTYPE_TRIMESH:
            if (m_geometry.IsCachingEnabled)
            {
                glDrawElements(GL_TRIANGLES, m_geometry.IndexesArraySize, GL_UNSIGNED_INT, 0);
            }
            else
            {
                glDrawElements(GL_TRIANGLES, m_geometry.IndexesArraySize, GL_UNSIGNED_INT, m_geometry->m_indexesArray);
            }
            break;
        default:
            break;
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

//...draw effects methods - pure virtual
- (void) drawBumpMap
{
    [self drawPrimitive];
    
    // if effect is not cached (textures and so on)
    // cache it
    
    // create the normalization cube map
    
    // compute the light vector in tangent space for each vertex
    
    // 
    
    return;
}

- (void) drawEnvironmentMap { return; }

- (void) drawGlossMap { return; }

- (void) drawPlanarReflection { return; }

- (void) drawPlanarShadow { return; }

- (void) drawProjectedTexture { return; }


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
            
            NSLog(@"Negative Zeta: %hhu %hhu %hhu", bytePtr[0], bytePtr[1], bytePtr[2]);
            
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
            
            NSLog(@"data %hhu %hhu %hhu", bytePtr[0], bytePtr[1], bytePtr[2]);
            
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
