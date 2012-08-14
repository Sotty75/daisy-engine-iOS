//
//  DSRendererOpenGLES1.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 7/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSOpenGLES1Renderer.h"
#import "DSCamera_New.h"
#import "DSGeometry_New.h"


@implementation DSOpenGLES1Renderer

- (id) init
{
    if (self = [super init])
    {
        m_maxLights = 0;
        m_maxTextures = 0;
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

    //...combined stencil/depth buffer is not supported in iOS simulator
    NSString *rendererDescription = [NSString stringWithUTF8String:(const char*)glGetString(GL_RENDERER)];
    
    //...if using the software renderer, use two separate buffers
    if ([rendererDescription isEqualToString:@"Apple lklkjSoftware Renderer"])
    {
        //...create the depth buffer
        glGenRenderbuffersOES(1, &m_depthRenderBuffer);
        glBindRenderbufferOES(GL_RENDERBUFFER_OES, m_depthRenderBuffer);
        
        //...attach the depth buffer to the frame buffer (n iOS 4.0 and later, separate stencil buffers are not supported).
        glRenderbufferStorageOES(GL_RENDERBUFFER_OES, GL_DEPTH_COMPONENT16_OES, m_width, m_height);
        glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_DEPTH_ATTACHMENT_OES, GL_RENDERBUFFER_OES, m_depthRenderBuffer);
        glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_STENCIL_ATTACHMENT_OES, GL_RENDERBUFFER_OES, m_depthRenderBuffer);

        //...create the stencil buffer
        glGenRenderbuffersOES(1, &m_stencilRenderBuffer);
        glBindRenderbufferOES(GL_RENDERBUFFER_OES, m_stencilRenderBuffer);
        
        //...attach the srencil buffer to the frame buffer (n iOS 4.0 and later, separate stencil buffers are not supported).
        glRenderbufferStorageOES(GL_RENDERBUFFER_OES, GL_STENCIL_INDEX8_OES, m_width, m_height);
        glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_DEPTH_ATTACHMENT_OES, GL_RENDERBUFFER_OES, m_stencilRenderBuffer);
        glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_STENCIL_ATTACHMENT_OES, GL_RENDERBUFFER_OES, m_stencilRenderBuffer);        
    }
    else
    {
        //...create the depth/stencil combined buffer
        glGenRenderbuffersOES(1, &m_depthstencilRenderBuffer);
        glBindRenderbufferOES(GL_RENDERBUFFER_OES, m_depthstencilRenderBuffer);
        
        //...attach the depth/stencil buffer to the frame buffer (n iOS 4.0 and later, separate stencil buffers are not supported).
        glRenderbufferStorageOES(GL_RENDERBUFFER_OES, GL_DEPTH24_STENCIL8_OES, m_width, m_height);
        glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_DEPTH_ATTACHMENT_OES, GL_RENDERBUFFER_OES, m_depthstencilRenderBuffer);
        glFramebufferRenderbufferOES(GL_FRAMEBUFFER_OES, GL_STENCIL_ATTACHMENT_OES, GL_RENDERBUFFER_OES, m_depthstencilRenderBuffer);
    }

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
- (void) setZBufferState:(DSZBufferState*)state { return; }
- (void) setAlphaState:(DSAlphaState*)state { return; }
- (void) setMaterialState:(DSMaterialState*)state { return; }
- (void) setFogState:(DSFogState*)state { return; }
- (void) setCullState:(DSCullState*)state { return; }
- (void) setShadingState:(DSShadingState*)state { return; }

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

//...pipeline - pure virtual methods...all stubbed for implementation in derived class...//
- (void) enableLight:(DSLight_New*)light withId:(int)i { return; }
- (void) disableLight:(DSLight_New*)light withId:(int)i { return; }
- (void) enableVertices { return; }
- (void) enableNormals { return; }
- (void) disableVertices { return; }
- (void) disableNormals { return; }
- (void) enableColorRGBAs { return; }
- (void) enableColorRGBs { return; }
- (void) disableColorRGBAs { return; }
- (void) disableColorRGBs { return; }
- (void) enableTexture:(DSTexture*)light forUnit:(int)texUnit WithId:(int)i { return; }
- (void) disableTexture:(DSTexture*)light forUnit:(int)texUnit WithId:(int)i { return; }
- (void) setWorldTransformation { return; }
- (void) setScreenTransformation { return; }
- (void) restoreWorldTransformation { return; }
- (void) restoreScreenTransformation { return; }
- (void) drawElements { return; }


@end
