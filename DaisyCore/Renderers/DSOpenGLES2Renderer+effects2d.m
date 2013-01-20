//
//  DSOpenGLES2Renderer+effects2d.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/31/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSOpenGLES2Renderer+effects2d.h"
#import "DSGeometry.h"
#import "DS2DQuad.h"


@implementation DSOpenGLES2Renderer (effects2d)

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
    
    [self onBeforeDrawElements];
    [self drawElements];
    [self onAfterDrawElements];
    
    if (m_allowWorldTransform)
        [self restoreWorldTransformation];
    else
        [self restoreScreenTransformation];
    
    [self disableTextures];
    
    [self disableVertices];
    
    return;
}


@end
