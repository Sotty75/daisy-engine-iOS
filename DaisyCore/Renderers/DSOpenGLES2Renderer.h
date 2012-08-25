//
//  DSOpenGLES2Renderer.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 7/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <GLKit/GLKit.h>
#import "DSRenderer.h"
#import "DSShaderManager.h"
#import "DSStack.h"
#import "DSTransformation.h"

@interface DSOpenGLES2Renderer : DSRenderer
{
    //...buffer idetifiers
    GLuint m_frameBuffer;
    GLuint m_colorRenderBuffer;
    GLuint m_depthstencilRenderBuffer;
    
    //...for compatibility with the simulator
    GLuint m_depthRenderBuffer;
    GLuint m_stencilRenderBuffer;
    
    DSShaderManager *m_shaderManager;
    DSStack *m_matrixStack;
    DSTransformation *m_currentTransform;
}

@end
