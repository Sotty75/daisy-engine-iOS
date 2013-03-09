//
//  DSOpenGLES2Renderer+debug.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/31/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSOpenGLES2Renderer+debug.h"
#import "DSGeometry.h"
#import "DSEffectTypes.h"

@implementation DSOpenGLES2Renderer (debug)

#pragma mark -
#pragma mark Debug Effects

- (void) drawDebugInfo
{
    [m_redundantCallsFilter bindElementArrayBuffer:0];
    
    [m_localEffect enableDebugShader];
    
    //...apply the projection/modelview transform
    [m_redundantCallsFilter updateUniformMatrix4f:m_localEffect.UniformColorShader.Uniforms.Projection
                                        withCount:1
                                     useTranspose:0
                                       withValues:m_projectionMatrix.m];
 
    [m_redundantCallsFilter updateUniformMatrix4f:m_localEffect.UniformColorShader.Uniforms.ModelView
                                        withCount:1
                                     useTranspose:0
                                       withValues:[m_currentTransform getHomogeneousMatrix].m];
    
    // pass normals vertices to shader
    [m_redundantCallsFilter bindArrayBuffer:m_localEffect->m_normalsDebugArrayVBO];
    glEnableVertexAttribArray(m_localEffect.UniformColorShader.Attributes.VertexPosition);
    glVertexAttribPointer(m_localEffect.UniformColorShader.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, 0, 0);
    // set normals color
    [m_redundantCallsFilter updateUniform3f:m_localEffect.UniformColorShader.Uniforms.MaterialDiffuseColor
                                     withV0:1.0 withV1:1.0 withV2:1.0];
    // draw normal lines
    glDrawArrays(GL_LINES, 0, 2*m_geometry.VertexCount - 1);
    
    // pass tangents vertices to shader
    [m_redundantCallsFilter bindArrayBuffer:m_localEffect->m_tangentsDebugArrayVBO];
    glEnableVertexAttribArray(m_localEffect.UniformColorShader.Attributes.VertexPosition);
    glVertexAttribPointer(m_localEffect.UniformColorShader.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, 0, 0);
    // set tangents color
    [m_redundantCallsFilter updateUniform3f:m_localEffect.UniformColorShader.Uniforms.MaterialDiffuseColor
                                     withV0:0.0 withV1:1.0 withV2:1.0];

    // draw tangents lines
    glDrawArrays(GL_LINES, 0, 2*m_geometry.VertexCount - 1);
    
    // pass binormal vertices to shader
    [m_redundantCallsFilter bindArrayBuffer:m_localEffect->m_binormalDebugArrayVBO];
    glEnableVertexAttribArray(m_localEffect.UniformColorShader.Attributes.VertexPosition);
    glVertexAttribPointer(m_localEffect.UniformColorShader.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, 0, 0);
    // set binormal color
    [m_redundantCallsFilter updateUniform3f:m_localEffect.UniformColorShader.Uniforms.MaterialDiffuseColor
                                     withV0:1.0 withV1:0.0 withV2:1.0];

    // draw binormal lines
    glDrawArrays(GL_LINES, 0, 2*m_geometry.VertexCount - 1);
    
    
    [m_redundantCallsFilter bindArrayBuffer:0];
    glDisableVertexAttribArray(m_localEffect.UniformColorShader.Attributes.VertexPosition);
    
    return;
}

- (void) drawDebugLine:(GLfloat*)array withEffect:(DSEffect *)effect
{
    // Release the current vertex and index buffers bound
    // to the rendering context
    [m_redundantCallsFilter bindElementArrayBuffer:0];
    [m_redundantCallsFilter bindArrayBuffer:0];
    
    m_localEffect = effect;
    m_localShader = m_localEffect.Shader;
    [m_localShader enable];
    
    //...apply the projection/modelview transform
    
    [m_redundantCallsFilter updateUniformMatrix4f:m_localEffect.Shader.Uniforms.Projection
                                        withCount:1
                                     useTranspose:0
                                       withValues:m_projectionMatrix.m];

    [m_redundantCallsFilter updateUniformMatrix4f:m_localEffect.Shader.Uniforms.ModelView
                                        withCount:1
                                     useTranspose:0
                                       withValues:[m_currentTransform getHomogeneousMatrix].m];
    
    // enable vertex attribute array in the shader
    glEnableVertexAttribArray(m_localEffect.Shader.Attributes.VertexPosition);
    
    // pass line vertices to shader
    glVertexAttribPointer(m_localEffect.Shader.Attributes.VertexPosition, 3, GL_FLOAT, GL_FALSE, 0, array);
    
    // set line color
    [m_redundantCallsFilter updateUniform3f:m_localEffect.UniformColorShader.Uniforms.MaterialDiffuseColor
                                     withV0:1.0 withV1:0.0 withV2:0.0];

    // draw normal lines
    glDrawArrays(GL_LINES, 0, 2);
    
    // disables the vertex attributes array
    glDisableVertexAttribArray(m_localEffect.UniformColorShader.Attributes.VertexPosition);
    
    return;
}



@end
