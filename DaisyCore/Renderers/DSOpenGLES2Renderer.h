//
//  DSOpenGLES2Renderer.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 7/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <GLKit/GLKit.h>
#import "DSStack.h"
#import "DSRenderer.h"
#import "DSTransform.h"
#import "DSShaderManager.h"

@interface DSOpenGLES2Renderer : DSRenderer
{
    //...buffer idetifiers
    GLuint m_frameBuffer;
    GLuint m_sampleBuffer;
    GLuint m_sampleColorRenderBuffer;
    GLuint m_sampleDepthRenderBuffer;
    GLuint m_colorRenderBuffer;
    GLuint m_depthstencilRenderBuffer;

    //...offscreen rendering buffers
    GLuint m_offScreenFrameBuffer;
    GLuint m_colorTextureBufferName;
    GLuint m_depthTextureBufferName;
    GLuint m_stencilTextureBufferName;
    DSTexture *m_offscreenColorTexture;
    DSTexture *m_offscreenDepthTexture;
    DSTexture *m_offscreenStencilTexture;
    
    DSShaderManager *m_shaderManager;
    DSStack *m_matrixStack;
    DSTransform *m_currentTransform;
    
    // Depth state enabled
    GLboolean m_isDepthStateSet;
}

@end
