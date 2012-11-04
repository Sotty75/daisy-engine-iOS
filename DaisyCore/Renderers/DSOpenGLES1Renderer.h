//
//  DSRendererOpenGLES1.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 7/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <GLKit/GLKit.h>
#import "DSRenderer.h"
#import "DSShaderManager.h"
#import "DSTransformation.h"

@interface DSOpenGLES1Renderer : DSRenderer
{
    //...buffer idetifiers
    GLuint m_frameBuffer;
    GLuint m_colorRenderBuffer;
    GLuint m_depthstencilRenderBuffer;

    //...for compatibility with the simulator
    GLuint m_depthRenderBuffer;
    GLuint m_stencilRenderBuffer;
    
    
    DSTransformation *m_currentTransform;
}

@end
