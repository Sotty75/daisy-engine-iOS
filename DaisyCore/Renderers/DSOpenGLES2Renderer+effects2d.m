//
//  DSOpenGLES2Renderer+effects2d.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/31/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSOpenGLES2Renderer+effects2d.h"
#import "DS2DQuad.h"
#import "DSEffectTypes.h"
#import "DSGeometry.h"


@implementation DSOpenGLES2Renderer (effects2d)

- (void) drawQuad
{    
    [m_redundantCallsFilter updateUniform1f:m_localShader.Uniforms.Transparency withV0:((DS2DQuad*)m_geometry).Alpha];
    
    if (m_allowGlobalState)
        [self setGlobalState:m_geometry.States];
    
    [self loadTextures];
    [self setWorldTransformation];
    [self enableQuadVAO];
    [self onBeforeDrawElements];
    [self drawElements];
    [self onAfterDrawElements];
    [self disableQuadVAO];
    [self restoreWorldTransformation];
    [self unloadTextures];
    
    return;
}

- (void) enableQuadVAO
{
    if (m_globalEffect != nil && m_useGlobalEffectShader == YES)
    {
        [m_redundantCallsFilter bindVertexArrayObject:[[m_geometry.VAOs objectForKey:m_globalEffect.Shader.ProgramName] intValue]];
    }
    else
    {
        [m_redundantCallsFilter bindVertexArrayObject:[[m_geometry.VAOs objectForKey:m_localShader.ProgramName] intValue]];
    }
}

- (void) disableQuadVAO
{
    [m_redundantCallsFilter bindVertexArrayObject:0];
}


@end
