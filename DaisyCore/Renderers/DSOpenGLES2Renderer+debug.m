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
    // Release the current vertex and index buffers bound
    // to the rendering context
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);
    glBindBuffer(GL_ARRAY_BUFFER, 0);
    
    m_localEffect = effect;
    m_localShader = m_localEffect.Shader;
    [m_localShader enable];
    
    //...apply the projection/modelview transform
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



@end
