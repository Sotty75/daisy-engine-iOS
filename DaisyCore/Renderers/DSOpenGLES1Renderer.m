//
//  DSRendererOpenGLES1.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 7/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSOpenGLES1Renderer.h"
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
#import "DSTextureEffect.h"
#import "DSBumpMapEffect.h"

@implementation DSOpenGLES1Renderer

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init])
    {
        glGetIntegerv(GL_MAX_LIGHTS, &m_maxLights);
        glGetIntegerv(GL_MAX_TEXTURE_UNITS, &m_maxTextures);
    }
    
    return self;
}

- (void) createRendererForContext:(EAGLContext *)context fromDrawable:(CAEAGLLayer*) eaglLayer
{
    //...base class data initialization
    [super createRendererForContext:context fromDrawable:eaglLayer];
    
    //...generate the render buffer and the frame buffer
    glGenRenderbuffersOES(1, &m_colorRenderBuffer);
    glGenFramebuffersOES(1, &m_frameBuffer);
    
    //...bind framebuffer and renderbuffer, in order to modify/consume it by forthcoming operations
    glBindRenderbufferOES(GL_RENDERBUFFER_OES, m_colorRenderBuffer);
    glBindFramebufferOES(GL_FRAMEBUFFER_OES, m_frameBuffer);
    [context renderbufferStorage:GL_RENDERBUFFER fromDrawable:eaglLayer];
    
    //...attach our color buffer to the frame buffer
    glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_COLOR_ATTACHMENT0_OES, GL_RENDERBUFFER_OES, m_colorRenderBuffer);
    
    //...get width and height of the color buffer
    glGetRenderbufferParameterivOES(GL_RENDERBUFFER_OES, GL_RENDERBUFFER_WIDTH_OES, &m_width);
    glGetRenderbufferParameterivOES(GL_RENDERBUFFER_OES, GL_RENDERBUFFER_HEIGHT_OES, &m_height);

    //...create the depth/stencil combined buffer
    glGenRenderbuffersOES(1, &m_depthstencilRenderBuffer);
    glBindRenderbufferOES(GL_RENDERBUFFER_OES, m_depthstencilRenderBuffer);
    
    //...attach the depth/stencil buffer to the frame buffer (n iOS 4.0 and later, separate stencil buffers are not supported).
    glRenderbufferStorageOES(GL_RENDERBUFFER_OES, GL_DEPTH24_STENCIL8_OES, m_width, m_height);
    glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_DEPTH_ATTACHMENT_OES, GL_RENDERBUFFER_OES, m_depthstencilRenderBuffer);
    glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_STENCIL_ATTACHMENT_OES, GL_RENDERBUFFER_OES, m_depthstencilRenderBuffer);

    //...rebind the color buffer as current render buffer (it was replaced by the depth buffer
    glBindRenderbufferOES(GL_RENDERBUFFER_OES, m_colorRenderBuffer);
        
    return;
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
            glEnable(GL_ALPHA_TEST);
            GLuint alphaFunction;
            
            switch (state.AlphaTestFactor)
            {
                case DS_TEST_ALWAYS:
                    alphaFunction = GL_ALWAYS;
                    break;
                case DS_TEST_EQUAL:
                    alphaFunction = GL_EQUAL;
                    break;
                case DS_TEST_GEQUAL:
                    alphaFunction = GL_GEQUAL;
                    break;
                case DS_TEST_GREATER:
                    alphaFunction = GL_GREATER;
                    break;
                case DS_TEST_LEQUAL:
                    alphaFunction = GL_LEQUAL;
                    break;
                case DS_TEST_LESS:
                    alphaFunction = GL_LESS;
                    break;
                case DS_TEST_NEVER:
                    alphaFunction = GL_NEVER;
                    break;
                case DS_TEST_NOTEQUAL:
                    alphaFunction = GL_NOTEQUAL;
                    break;
                default:
                    alphaFunction = GL_ALWAYS;
                    break;
            }
            
            glAlphaFunc(alphaFunction, state.AlphaTestFactor);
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
                case DS_SBF_DST_COLOR:
                    srcFactor = GL_DST_COLOR;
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
                case DS_DBF_ONE_MINUS_SRC_COLOR:
                    dstFactor = GL_ONE_MINUS_SRC_COLOR;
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
        glDisable(GL_ALPHA_TEST);
    }
    return;
}

- (void) setMaterialState:(DSMaterialState*)state
{
    glMaterialfv(GL_FRONT_AND_BACK, GL_AMBIENT, state.AmbientColor.v);
    glMaterialfv(GL_FRONT_AND_BACK, GL_SPECULAR, state.SpecularColor.v);
    glMaterialfv(GL_FRONT_AND_BACK, GL_EMISSION, state.EmissiveColor.v);
    glMaterialfv(GL_FRONT_AND_BACK, GL_DIFFUSE, state.DiffuseColor.v);
    glMaterialf(GL_FRONT_AND_BACK, GL_SHININESS, state.Shininess);

    return;
}

- (void) setFogState:(DSFogState*)state
{
    if (state.Enabled)
    {
        glEnable(GL_FOG);

        GLuint fogMode;
        GLuint fogHint;
        
        switch (state.Mode)
        {
            case DS_FOG_MODE_LINEAR:
                fogMode = GL_LINEAR;
                break;
            case DS_FOG_MODE_EXP:
                fogMode = GL_EXP;
                break;
            case DS_FOG_MODE_EXPSQR:
                fogMode = GL_EXP2;
                break;
            default:
                fogMode = GL_LINEAR;
                break;
        }
        
        switch (state.Hint)
        {
            case DS_FOG_DONT_CARE:
                fogHint = GL_DONT_CARE;
                break;
            case DS_FOG_FASTEST:
                fogHint = GL_FASTEST;
                break;
            case DS_FOG_NICEST:
                fogHint = GL_NICEST;
                break;
            default:
                fogHint = GL_DONT_CARE;
                break;
        }
        
        glFogf(GL_FOG_MODE, fogMode);
        glFogf(GL_FOG_HINT, fogHint);
        glFogf(GL_FOG_DENSITY, state.Density);
        glFogf(GL_FOG_START, state.Start);
        glFogf(GL_FOG_END, state.End);
        glFogfv(GL_FOG_COLOR, state.Color.v);

    }
    else
    {
        glDisable(GL_FOG);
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
    GLuint shadeModel;
    
    switch (state.Shade)
    {
        case DS_SM_FLAT:
            shadeModel = GL_FLAT;
            break;
        case DS_SM_SMOOTH:
            shadeModel = GL_SMOOTH;
            break;
        default:
            shadeModel = GL_SMOOTH;
            break;
    }
    
    glShadeModel(shadeModel);
    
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
    GLKMatrix4 projection = GLKMatrix4MakeFrustum(self.Camera.RMin, self.Camera.RMax, 
                                                  self.Camera.UMin, self.Camera.UMax, 
                                                  self.Camera.DMin, self.Camera.DMax);
    glMatrixMode(GL_PROJECTION);
    glLoadMatrixf(projection.m);
    
    return;
}

// ...executed only if the camera frustum is changed
- (void) updateCameraPosition
{
    glMatrixMode(GL_MODELVIEW);
    glLoadIdentity();
    glLoadMatrixf(m_camera.LookAtMatrix.m);
    
    return;
}


//...pipeline - pure virtual methods...all stubbed for implementation in derived class...//
- (void) enableLight:(DSLight_New*)light withId:(int)i
{
    glEnable(GL_LIGHTING);
    
    int lightID = -1;
    
    glEnable(GL_LIGHT0 + i);
    lightID = GL_LIGHT0 + i;
    
    //...initialize the matrix mode
    glMatrixMode(GL_MODELVIEW);
    
    //...we push the current matrix (set to be equal to the lookAt Matrix)
    glPushMatrix();
    glLoadIdentity();
    
    //...set light properties
    GLKVector4 position = GLKVector4MakeWithVector3([light getLocation], 1);
    
    //...for directional lights the W value is set to 0
    if (light.Type == DS_LT_DIRECTIONAL || light.Type == DS_LT_SPOT)
    {
        position.w = 0;
    }
    
    glLightfv(lightID, GL_POSITION, position.v);
    glLightfv(lightID, GL_AMBIENT, GLKVector4MultiplyScalar(light.AmbientColor, light.Intensity).v);
    glLightfv(lightID, GL_DIFFUSE, GLKVector4MultiplyScalar(light.DiffuseColor, light.Intensity).v);
    glLightfv(lightID, GL_SPECULAR, GLKVector4MultiplyScalar(light.SpecularColor, light.Intensity).v);

    //...depending on the light type, additional light properties are processed
    if (light.Type == DS_LT_SPOT || light.Type == DS_LT_POINT)
    {
        glLightfv(lightID, GL_SPOT_DIRECTION, [light getDirectionVector].v);
        glLightf(lightID, GL_SPOT_EXPONENT, light.SpotExponent);
        glLightf(lightID, GL_SPOT_CUTOFF, light.SpotCutoff);
     
        if  (light.Attenuate)
        {
            glLightf(lightID, GL_CONSTANT_ATTENUATION, light.ConstantAttenuation);
            glLightf(lightID, GL_LINEAR_ATTENUATION, light.LinearAttenuation);
            glLightf(lightID, GL_QUADRATIC_ATTENUATION, light.QuadraticAttenuation);
        }
    }
    
    //...we pop the lookAtMatrix
    glPopMatrix();
    
    return;
}

- (void) disableLight:(DSLight_New*)light withId:(int)i
{
    glDisable(GL_LIGHTING);
    glDisable(GL_LIGHT0 + i);

    return;
}

- (void) enableVertices
{
    
    //...set vertex array
    glEnableClientState(GL_VERTEX_ARRAY);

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
                    glBufferData(GL_ARRAY_BUFFER, m_localEffect.ColorsArraySize*sizeof(GLfloat), &(m_localEffect->m_colorRGBAs[0]), bufferingMode);
                }
                else
                {
                    glBufferData(GL_ARRAY_BUFFER, m_localEffect.ColorsArraySize*sizeof(GLfloat), &(m_localEffect->m_colorRGBs[0]), bufferingMode);
                }
            }
   
            // Attached Effect >> Textures Caching Logic
        }
        
        glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
        glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, m_geometry->m_indexesArrayVBO);
        glVertexPointer(3, GL_FLOAT, m_geometry.Stride, 0);
    }
    else
    {
        glVertexPointer(3, GL_FLOAT, m_geometry.Stride, m_geometry->m_interleavedArray);
    }

    return;
}

- (void) disableVertices
{
    glDisableClientState(GL_VERTEX_ARRAY);
    return;
}

- (void) enableNormals
{
    if (m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VN || m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VNT)
    {
        glEnableClientState(GL_NORMAL_ARRAY);
        
        if (m_geometry.IsCachingEnabled)
        {
            const GLvoid* normalOffset = (const GLvoid*)(m_geometry.NormalOffset);
            glBindBuffer(GL_ARRAY_BUFFER, m_geometry->m_interleavedArrayVBO);
            glNormalPointer(GL_FLOAT, m_geometry.Stride, normalOffset);
        }
        else
        {
            glNormalPointer(GL_FLOAT, m_geometry.Stride, (GLvoid*)(&(m_geometry->m_interleavedArray[m_geometry.NormalOffset/sizeof(GLfloat)])));
        }
    }
    
    return;
}


- (void) disableNormals
{
    if (m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VN || m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VNT)
    {
        glDisableClientState(GL_NORMAL_ARRAY);
    }

    return;
}

- (void) enableColorRGBAs
{
    if (m_localEffect->m_colorRGBAs != NULL)
    {
        glEnableClientState(GL_COLOR_ARRAY);
        glEnable(GL_COLOR_MATERIAL);
        
        if (m_geometry.IsCachingEnabled)
        {
            glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_colorsArrayVBO);
            glColorPointer(4, GL_FLOAT, 0, 0);
        }
        else
        {
            glColorPointer(4, GL_FLOAT, 0, m_localEffect->m_colorRGBAs);
        }
    }
    return;
}

- (void) enableColorRGBs
{
    if (m_localEffect->m_colorRGBs != NULL)
    {
        glEnableClientState(GL_COLOR_ARRAY);
        glEnable(GL_COLOR_MATERIAL);

        if (m_geometry.IsCachingEnabled)
        {
            glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_colorsArrayVBO);
            glColorPointer(3, GL_FLOAT, 0, 0);
        }
        else
        {
            glColorPointer(3, GL_FLOAT, 0, m_localEffect->m_colorRGBs);
        }
    }

    return;
}

- (void) disableColorRGBAs
{
    if (m_localEffect->m_colorRGBAs != NULL)
    {
        glDisableClientState(GL_COLOR_ARRAY);
    }

    return;
}

- (void) disableColorRGBs
{
    if (m_localEffect->m_colorRGBs != NULL)
    {
        glDisableClientState(GL_COLOR_ARRAY);
    }

    return;
}
- (void) enableTexture:(DSTexture*)texture forUnit:(int)texUnit
{
    int texUnitId = GL_TEXTURE0 + texUnit;
    glEnableClientState(GL_TEXTURE_COORD_ARRAY);
    
    if (texture.IsTextureBuffered == NO)
    {
        texture.IsTextureBuffered = YES;
        
        glGenTextures(1, &(texture->m_textureBufferName));
        glActiveTexture(texUnitId);
        glEnable(GL_TEXTURE_2D);
        glBindTexture(GL_TEXTURE_2D, texture->m_textureBufferName);        
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, texture->m_textureWidth, texture->m_textureHeight, 0, GL_RGBA, GL_UNSIGNED_BYTE, texture->m_textureData);
        glGenerateMipmap(GL_TEXTURE_2D);
    }
    else
    {
        glActiveTexture(texUnitId);
        glEnable(GL_TEXTURE_2D);
        glBindTexture(GL_TEXTURE_2D, texture->m_textureBufferName);
    }

    [self setTextureParameters:texture];
    [self setTextureEnvironment:texture];
    
    // Temporary...To be modified when setting separately the texture coordinates array per each texture unit...
    if (m_geometry.IsCachingEnabled)
    {
        glBindBuffer(GL_ARRAY_BUFFER, m_geometry.Effect->m_textureVBOs[texUnit]);
        glTexCoordPointer(2, GL_FLOAT, 0, 0);
    }
    else
    {
        GLfloat* textureArrayPointer = [[m_geometry.Effect.TexturesUVs objectAtIndex:texUnit] pointerValue];
        glTexCoordPointer(2, GL_FLOAT, 0, textureArrayPointer);
    }
    
    return;
}

- (void) disableTexture:(DSTexture*)texture forUnit:(int)texUnit
{
    glActiveTexture(GL_TEXTURE + texUnit);
    glDisable(GL_TEXTURE_2D);
    glDisableClientState(GL_TEXTURE_COORD_ARRAY);
    return;
}

- (void) setWorldTransformation
{
    // ...push current transformation matrix  in order to not
    // overwrite the current world transformation.
    // Then load the world transformation from my geometry
    glMatrixMode(GL_MODELVIEW);
    glPushMatrix();
    glMultMatrixf([m_geometry.WorldTransform getHomogeneousMatrix].m);

    return;
}

- (void) restoreWorldTransformation
{
    glPopMatrix();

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
                // glColor4f(0, 0, 0, 1);
                glDrawElements(GL_TRIANGLES, m_geometry.IndexesArraySize, GL_UNSIGNED_INT, 0);
                // [(DSTriMesh*)m_geometry DrawMeshNormals_OpenGL11];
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


#pragma mark -
#pragma mark Effects Implementation

//...draw effects methods - pure virtual
- (void) drawBumpMap
{
    if (m_allowGlobalState)
        [self setGlobalState:m_geometry.States];

    [self enableVertices];
    
    if (m_allowNormals
        && (m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VN
            || m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VNT))
        [self enableNormals];
    
    if (m_allowWorldTransform)
        [self setWorldTransformation];
    else
        [self setScreenTransformation];
    
    if (m_allowColors && m_localEffect != nil)
    {
        if (m_localEffect->m_colorRGBAs != NULL)
            [self enableColorRGBAs];
    }
    
    glDisable(GL_COLOR_MATERIAL);
    
    GLKVector3 worldSpaceLightLocation = [((DSBumpMapEffect*)m_localEffect).Light getLocation];

    bool isInverted;
    GLKMatrix3 inverseModelMatrix = GLKMatrix3Invert([m_geometry.WorldTransform getRotateTransform], &isInverted);
    GLKVector3 objectSpaceLightLocation = GLKMatrix3MultiplyVector3(inverseModelMatrix, worldSpaceLightLocation);
        
    if (isInverted)
    {
        //Loop through vertices, calculate the tangent space transform of the light vector
        DSTriMesh * trimeshPointer = (DSTriMesh*) m_geometry;
        GLuint strideByFloat = m_geometry.Stride / sizeof(GLfloat);
        
        for(int i=0; i < m_geometry.VertexCount; i++)
        {
            GLKVector3 lightVector = GLKVector3Make(objectSpaceLightLocation.x - m_geometry->m_interleavedArray[strideByFloat*i+0],
                                                    objectSpaceLightLocation.y - m_geometry->m_interleavedArray[strideByFloat*i+1],
                                                    objectSpaceLightLocation.z - m_geometry->m_interleavedArray[strideByFloat*i+2]);
            
            lightVector = GLKVector3Add(lightVector, GLKVector3Make(1, 1, 1));
            lightVector = GLKVector3MultiplyScalar(lightVector, 0.5);
            
            GLfloat tangent_w = trimeshPointer->m_tangentArray[4*i+3];
            
            GLKVector3 tangent = GLKVector3Make(trimeshPointer->m_tangentArray[4*i+0],
                                                trimeshPointer->m_tangentArray[4*i+1],
                                                trimeshPointer->m_tangentArray[4*i+2]);
            
            GLKVector3 normal = GLKVector3Make(m_geometry->m_interleavedArray[strideByFloat*i+3],
                                               m_geometry->m_interleavedArray[strideByFloat*i+4],
                                               m_geometry->m_interleavedArray[strideByFloat*i+5]);
                                               
            GLKVector3 binormal = GLKVector3MultiplyScalar(GLKVector3CrossProduct(normal, tangent), tangent_w);
                        
            
            //Calculate tangent space light vector
            GLKVector3 tangentSpaceLightVector = GLKVector3Normalize(GLKVector3Make(GLKVector3DotProduct(lightVector, tangent),
                                                                                    GLKVector3DotProduct(lightVector, binormal),
                                                                                    GLKVector3DotProduct(lightVector, normal)));
            m_localEffect->m_colorRGBAs[4*i+0] = tangentSpaceLightVector.x;
            m_localEffect->m_colorRGBAs[4*i+1] = tangentSpaceLightVector.y;
            m_localEffect->m_colorRGBAs[4*i+2] = tangentSpaceLightVector.z;
            m_localEffect->m_colorRGBAs[4*i+3] = 0;
        }
        
        glBufferSubData(GL_ARRAY_BUFFER, 0, m_localEffect.ColorsArraySize*sizeof(GLfloat), m_localEffect->m_colorRGBAs);
    }
    
    //Bind normal map to texture unit 0
    DSTexture *normalMap = [m_localEffect.Textures objectAtIndex:0];

    glActiveTexture(GL_TEXTURE0);
    glEnable(GL_TEXTURE_2D);
    glEnableClientState(GL_TEXTURE_COORD_ARRAY);

    if (normalMap.IsTextureBuffered == NO)
    {
        normalMap.IsTextureBuffered = YES;
        
        glGenTextures(1, &(normalMap->m_textureBufferName));
        glBindTexture(GL_TEXTURE_2D, normalMap->m_textureBufferName);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, normalMap->m_textureWidth, normalMap->m_textureHeight, 0, GL_RGBA,
                     GL_UNSIGNED_BYTE, normalMap->m_textureData);
        glGenerateMipmap(GL_TEXTURE_2D);
    }
    else
        glBindTexture(GL_TEXTURE_2D, normalMap->m_textureBufferName);
    
    if (m_geometry.IsCachingEnabled)
    {
        glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_textureVBOs[0]);
        glTexCoordPointer(2, GL_FLOAT, 0, 0);
    }
    else
    {
        GLfloat* normalMapArrayPointer = [[m_localEffect.TexturesUVs objectAtIndex:0] pointerValue];
        glTexCoordPointer(2, GL_FLOAT, 0, normalMapArrayPointer);
    }
    
    [self setTextureParameters:normalMap];
    [self setTextureEnvironment:normalMap];
    
    [self drawElements];
  
    DSTexture *decal = [m_localEffect.Textures objectAtIndex:1];
    glActiveTexture(GL_TEXTURE0);
    glEnable(GL_TEXTURE_2D);
    glEnableClientState(GL_TEXTURE_COORD_ARRAY);
    
    if (decal.IsTextureBuffered == NO)
    {
        decal.IsTextureBuffered = YES;
        glGenTextures(1, &(decal->m_textureBufferName));
        glBindTexture(GL_TEXTURE_2D, decal->m_textureBufferName);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, decal->m_textureWidth, decal->m_textureHeight, 0, GL_RGBA,
                     GL_UNSIGNED_BYTE, decal->m_textureData);
        glGenerateMipmap(GL_TEXTURE_2D);
    }
    else
        glBindTexture(GL_TEXTURE_2D, decal->m_textureBufferName);
    
    [self setTextureParameters:decal];
    [self setTextureEnvironment:decal];
    
    if (m_geometry.IsCachingEnabled)
    {
        glBindBuffer(GL_ARRAY_BUFFER, m_localEffect->m_textureVBOs[1]);
        glTexCoordPointer(2, GL_FLOAT, 0, 0);
    }
    else
    {
        GLfloat* decalArrayPointer = [[m_localEffect.TexturesUVs objectAtIndex:1] pointerValue];
        glTexCoordPointer(2, GL_FLOAT, 0, decalArrayPointer);
    }
    
    glBlendFunc(GL_DST_COLOR, GL_SRC_COLOR);
    glEnable(GL_BLEND);
    
    [self drawElements];
    
    glActiveTexture(GL_TEXTURE1);
    glDisable(GL_TEXTURE_2D);

    glActiveTexture(GL_TEXTURE0);
    glDisable(GL_TEXTURE_2D);
    
    glDisableClientState(GL_TEXTURE_COORD_ARRAY);
    
    if (m_allowColors && m_localEffect != nil)
    {
        if (m_localEffect->m_colorRGBAs != NULL)
            [self disableColorRGBAs];
    }
        
    if (m_allowWorldTransform)
        [self restoreWorldTransformation];
    else
        [self restoreScreenTransformation];
    
    [self disableVertices];
    
    if (m_allowNormals
        && (m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VN
            || m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VNT))
        [self disableNormals];
    
    return;
}

- (void) drawEnvironmentMap { return; }

- (void) drawGlossMap { return; }

- (void) drawPlanarReflection { return; }

- (void) drawPlanarShadow { return; }

- (void) drawProjectedTexture { return; }

#pragma mark -
#pragma mark Helper Methods

- (void) setTextureEnvironment:(DSTexture*)texture
{
    switch (texture.Apply)
    {
        case DS_TAM_ADD:
            glTexEnvi(GL_TEXTURE_ENV, GL_TEXTURE_ENV_MODE, GL_ADD);
            break;
        case DS_TAM_BLEND:
            glTexEnvi(GL_TEXTURE_ENV, GL_TEXTURE_ENV_MODE, GL_BLEND);
            break;
        case DS_TAM_COMBINE:
            glTexEnvi(GL_TEXTURE_ENV, GL_TEXTURE_ENV_MODE, GL_COMBINE);
            break;
        case DS_TAM_DECAL:
            glTexEnvi(GL_TEXTURE_ENV, GL_TEXTURE_ENV_MODE, GL_DECAL);
            break;
        case DS_TAM_MODULATE:
            glTexEnvi(GL_TEXTURE_ENV, GL_TEXTURE_ENV_MODE, GL_MODULATE);
            break;
        case DS_TAM_REPLACE:
            glTexEnvi(GL_TEXTURE_ENV, GL_TEXTURE_ENV_MODE, GL_REPLACE);
            break;
        default:
            glTexEnvi(GL_TEXTURE_ENV, GL_TEXTURE_ENV_MODE, GL_MODULATE);
            break;
    }
    
    if (texture.Apply == DS_TAM_COMBINE)
    {
        switch (texture.CombineFuncRGB)
        {
            case DS_TACF_ADD:
                 glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_RGB, GL_ADD);
                break;
            case DS_TACF_ADD_SIGNED:
                 glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_RGB, GL_ADD_SIGNED);
                break;
            case DS_TACF_DOT3_RGBA:
                 glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_RGB, GL_DOT3_RGBA);
                break;
            case DS_TACF_DOT3_RGB:
                 glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_RGB, GL_DOT3_RGB);
                break;
            case DS_TACF_INTERPOLATE:
                 glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_RGB, GL_INTERPOLATE);
                break;
            case DS_TACF_MODULATE:
                 glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_RGB, GL_MODULATE);
                break;
            case DS_TACF_REPLACE:
                 glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_RGB, GL_REPLACE);
                break;
            case DS_TACF_SUBTRACT:
                 glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_RGB, GL_SUBTRACT);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_RGB, GL_REPLACE);
                break;
        }
        
        switch (texture.CombineFuncAlpha) {
            case DS_TACF_ADD:
                glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_ALPHA, GL_ADD);
                break;
            case DS_TACF_ADD_SIGNED:
                glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_ALPHA, GL_ADD_SIGNED);
                break;
            case DS_TACF_INTERPOLATE:
                glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_ALPHA, GL_INTERPOLATE);
                break;
            case DS_TACF_MODULATE:
                glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_ALPHA, GL_MODULATE);
                break;
            case DS_TACF_REPLACE:
                glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_ALPHA, GL_REPLACE);
                break;
            case DS_TACF_SUBTRACT:
                glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_ALPHA, GL_SUBTRACT);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_COMBINE_ALPHA, GL_REPLACE);
                break;
        }
        
        switch (texture.CombineSrc0_RGB)
        {
            case DS_TACS_CONSTANT:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC0_RGB, GL_CONSTANT);
                break;
            case DS_TACS_PREVIOUS:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC0_RGB, GL_PREVIOUS);
                break;
            case DS_TACS_PRIMARY_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC0_RGB, GL_PRIMARY_COLOR);
                break;
            case DS_TACS_TEXTURE:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC0_RGB, GL_TEXTURE);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC0_RGB, GL_PREVIOUS);
                break;
        }
        
        switch (texture.CombineSrc1_RGB)
        {
            case DS_TACS_CONSTANT:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC1_RGB, GL_CONSTANT);
                break;
            case DS_TACS_PREVIOUS:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC1_RGB, GL_PREVIOUS);
                break;
            case DS_TACS_PRIMARY_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC1_RGB, GL_PRIMARY_COLOR);
                break;
            case DS_TACS_TEXTURE:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC1_RGB, GL_TEXTURE);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC1_RGB, GL_PREVIOUS);
                break;
        }
        
        switch (texture.CombineSrc2_RGB)
        {
            case DS_TACS_CONSTANT:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC2_RGB, GL_CONSTANT);
                break;
            case DS_TACS_PREVIOUS:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC2_RGB, GL_PREVIOUS);
                break;
            case DS_TACS_PRIMARY_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC2_RGB, GL_PRIMARY_COLOR);
                break;
            case DS_TACS_TEXTURE:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC2_RGB, GL_TEXTURE);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC2_RGB, GL_PREVIOUS);
                break;

        }
        
        switch (texture.CombineSrc0_ALPHA)
        {
            case DS_TACS_CONSTANT:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC0_ALPHA, GL_CONSTANT);
                break;
            case DS_TACS_PREVIOUS:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC0_ALPHA, GL_PREVIOUS);
                break;
            case DS_TACS_PRIMARY_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC0_ALPHA, GL_PRIMARY_COLOR);
                break;
            case DS_TACS_TEXTURE:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC0_ALPHA, GL_TEXTURE);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC0_ALPHA, GL_PREVIOUS);
                break;
        }
        
        switch (texture.CombineSrc1_ALPHA)
        {
            case DS_TACS_CONSTANT:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC1_ALPHA, GL_CONSTANT);
                break;
            case DS_TACS_PREVIOUS:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC1_ALPHA, GL_PREVIOUS);
                break;
            case DS_TACS_PRIMARY_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC1_ALPHA, GL_PRIMARY_COLOR);
                break;
            case DS_TACS_TEXTURE:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC1_ALPHA, GL_TEXTURE);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC1_ALPHA, GL_PREVIOUS);
                break;
        }
        
        switch (texture.CombineSrc2_ALPHA)
        {
            case DS_TACS_CONSTANT:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC2_ALPHA, GL_CONSTANT);
                break;
            case DS_TACS_PREVIOUS:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC2_ALPHA, GL_PREVIOUS);
                break;
            case DS_TACS_PRIMARY_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC2_ALPHA, GL_PRIMARY_COLOR);
                break;
            case DS_TACS_TEXTURE:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC2_ALPHA, GL_TEXTURE);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_SRC2_ALPHA, GL_PREVIOUS);
                break;
        }
        
        switch (texture.CombineOp0_RGB)
        {
            case DS_TACO_ONE_MINUS_SRC_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND0_RGB, GL_ONE_MINUS_SRC_COLOR);
                break;
            case DS_TACO_ONE_MINUS_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND0_RGB, GL_ONE_MINUS_SRC_ALPHA);
                break;
            case DS_TACO_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND0_RGB, GL_SRC_ALPHA);
                break;
            case DS_TACO_SRC_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND0_RGB, GL_SRC_COLOR);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND0_RGB, GL_ONE_MINUS_SRC_COLOR);
                break;
        }
        
        switch (texture.CombineOp1_RGB)
        {
            case DS_TACO_ONE_MINUS_SRC_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND1_RGB, GL_ONE_MINUS_SRC_COLOR);
                break;
            case DS_TACO_ONE_MINUS_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND1_RGB, GL_ONE_MINUS_SRC_ALPHA);
                break;
            case DS_TACO_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND1_RGB, GL_SRC_ALPHA);
                break;
            case DS_TACO_SRC_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND1_RGB, GL_SRC_COLOR);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND1_RGB, GL_ONE_MINUS_SRC_COLOR);
                break;
        }
        
        switch (texture.CombineOp2_RGB)
        {
            case DS_TACO_ONE_MINUS_SRC_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND2_RGB, GL_ONE_MINUS_SRC_COLOR);
                break;
            case DS_TACO_ONE_MINUS_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND2_RGB, GL_ONE_MINUS_SRC_ALPHA);
                break;
            case DS_TACO_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND2_RGB, GL_SRC_ALPHA);
                break;
            case DS_TACO_SRC_COLOR:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND2_RGB, GL_SRC_COLOR);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND2_RGB, GL_ONE_MINUS_SRC_COLOR);
            break;}
        
        switch (texture.CombineOp0_ALPHA)
        {
            case DS_TACO_ONE_MINUS_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND0_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
                break;
            case DS_TACO_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND0_ALPHA, GL_SRC_ALPHA);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND0_ALPHA, GL_SRC_ALPHA);
            break;
        }
        
        switch (texture.CombineOp1_ALPHA)
        {
            case DS_TACO_ONE_MINUS_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND1_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
                break;
            case DS_TACO_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND1_ALPHA, GL_SRC_ALPHA);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND1_ALPHA, GL_SRC_ALPHA);
                break;
        }
        
        switch (texture.CombineOp2_ALPHA)
        {
            case DS_TACO_ONE_MINUS_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND2_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
                break;
            case DS_TACO_SRC_ALPHA:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND2_ALPHA, GL_SRC_ALPHA);
                break;
            default:
                glTexEnvi(GL_TEXTURE_ENV, GL_OPERAND2_ALPHA, GL_SRC_ALPHA);
            break;
        }
        
        switch (texture.CombineScale_RGB)
        {
            case DS_TACSC_ONE:
                glTexEnvf(GL_TEXTURE_ENV, GL_RGB_SCALE, 1.0f);
                break;
            case DS_TACSC_TWO:
                glTexEnvf(GL_TEXTURE_ENV, GL_RGB_SCALE, 2.0f);
                break;
            case DS_TACSC_FOUR:
                glTexEnvf(GL_TEXTURE_ENV, GL_RGB_SCALE, 4.0f);
                break;
            default:
                glTexEnvf(GL_TEXTURE_ENV, GL_RGB_SCALE, 1.0f);
                break;
        }

        switch (texture.CombineScale_ALPHA)
        {
            case DS_TACSC_ONE:
                glTexEnvf(GL_TEXTURE_ENV, GL_ALPHA_SCALE, 1.0f);
                break;
            case DS_TACSC_TWO:
                glTexEnvf(GL_TEXTURE_ENV, GL_ALPHA_SCALE, 2.0f);
                break;
            case DS_TACSC_FOUR:
                glTexEnvf(GL_TEXTURE_ENV, GL_ALPHA_SCALE, 4.0f);
                break;
            default:
                glTexEnvf(GL_TEXTURE_ENV, GL_ALPHA_SCALE, 1.0f);
                break;
        }

    }

    return;
}


- (void) setTextureParameters:(DSTexture*)texture
{
    switch (texture.Filter)
    {
        case DS_TF_LINEAR:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
            break;
        case DS_TF_NEAREST:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
            break;
        break;
        default:
            break;
    }
    
    switch (texture.Mipmap)
    {
        case DS_TMM_LINEAR:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
            break;
        case DS_TMM_LINEAR_LINEAR:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
            break;
        case DS_TMM_LINEAR_NEAREST:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_NEAREST);
            break;
        case DS_TMM_NEAREST:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
            break;
        case DS_TMM_NEAREST_LINEAR:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST_MIPMAP_LINEAR);
            break;
        case DS_TMM_NEAREST_NEAREST:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST_MIPMAP_NEAREST);
            break;
        default:
            break;
    }
    
    switch (texture.CoordU)
    {
        case DS_TCM_CLAMP:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
            break;
        case DS_TCM_MIRRORED_REPEAT:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_MIRRORED_REPEAT);
            break;
        case DS_TCM_CLAMP_EDGE:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
            break;
        case DS_TCM_REPEAT:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
            break;
        default:
            break;
    }
    
    switch (texture.CoordV)
    {
        case DS_TCM_CLAMP:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
            break;
        case DS_TCM_MIRRORED_REPEAT:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_MIRRORED_REPEAT);
            break;
        case DS_TCM_CLAMP_EDGE:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
            break;
        case DS_TCM_REPEAT:
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
            break;
        default:
            break;
    }
    
    return;
}

@end
