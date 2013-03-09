//
//  DSOpenGLES2Renderer+effects3d.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/31/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSOpenGLES2Renderer+effects3d.h"
#import "DSGlobalSettings.h"
#import "DSEffectTypes.h"
#import "DSGeometry.h"
#import "DSCamera_New.h"
#import "DSLight.h"

@implementation DSOpenGLES2Renderer (effects3d)

#pragma mark -
#pragma mark Generic Draw Primitive Method
- (void) drawPrimitive
{
    if (m_allowGlobalState)
        [self setGlobalState:m_geometry.States];
    
    [self enableVertices];
    
    if (m_allowNormals && (m_geometry.GeometryFormat != DS_GEOMETRYFORMAT_V3))
        [self enableNormals];
    
    if (m_allowColors && m_localEffect != nil)
    {
        if (m_localEffect->m_colorRGBAs != NULL)
            [self enableColorRGBAs];
        else if (m_localEffect->m_colorRGBs != NULL)
            [self enableColorRGBs];
    }
    
    if (m_allowTangents)
        [self enableTangents];
    
    if (m_allowTextures)
        [self enableTextures];
    
    if (m_allowLighting)
        [self enableLighting];
    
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
    
    if (m_allowTextures)
        [self disableTextures];
    
    if (m_allowTangents)
        [self disableTangents];
    
    if (m_allowColors && m_localEffect != nil)
    {
        if (m_localEffect->m_colorRGBAs != NULL)
            [self disableColorRGBAs];
        else if (m_localEffect->m_colorRGBs != NULL)
            [self disableColorRGBs];
    }
    
    if (m_allowNormals && (m_geometry.GeometryFormat != DS_GEOMETRYFORMAT_V3))
        [self disableNormals];
    
    [self disableVertices];
    
    if (m_allowLighting)
        [self disableLighting];
    
    return;
}


#pragma mark -
#pragma mark Pixel Lighting Geometry Rendering
- (void) drawPixelLighting
{
    if (m_allowGlobalState)
        [self setGlobalState:m_geometry.States];

    [self loadTextures];
    [self enableLighting];
    [self setWorldTransformation];
    [self onBeforeDrawElements];
    [self enablePixelLightingVAO];
    [self drawElements];
    [self disablePixelLightingVAO];
    [self onAfterDrawElements];
    [self restoreWorldTransformation];
    [self disableLighting];
    [self unloadTextures];
    
    return;
}

- (void) enablePixelLightingVAO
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

- (void) disablePixelLightingVAO
{
    [m_redundantCallsFilter bindVertexArrayObject:0];
}


#pragma mark -
#pragma mark Bump Map Implementation Effect
- (void) drawBumpMap
{
    if ([m_geometry.Lights count] == 0)
        return;
    
    [m_localEffect enableShader];
    
    if (m_allowGlobalState)
        [self setGlobalState:m_geometry.States];
    
    [self setWorldTransformation];
    
    //...enable sampler for texture units
    [m_redundantCallsFilter updateUniform1i:m_localShader->Textures[0] withV0:0];
    [m_redundantCallsFilter updateUniform1i:m_localShader->Textures[1] withV0:1];
    
    //...activate the normal map texture and the decal
    DSTexture *normalMapTexture = [m_localEffect.Textures objectAtIndex:0];
    DSTexture *decalTexture = [m_localEffect.Textures objectAtIndex:1];
    [m_redundantCallsFilter updateActiveTexture:GL_TEXTURE0];
    [m_redundantCallsFilter bindTexture:normalMapTexture->m_textureBufferName];
    [m_redundantCallsFilter updateActiveTexture:GL_TEXTURE1];
    [m_redundantCallsFilter bindTexture:decalTexture->m_textureBufferName];
    
    //...calculate the object space light and eye vector as it is used by the shader
    bool isInverted;
    GLKMatrix3 inverseModelMatrix = GLKMatrix3Invert([m_geometry.WorldTransform getRotateTransform], &isInverted);
    
    //...in case worldtransform can't be inverted we skip the algorithm
    if (isInverted)
    {
        GLKVector3 worldSpaceLightLocation = [[m_geometry.Lights objectAtIndex:0] getLocation];
        GLKVector3 worldSpaceEyeVector = [m_camera getLocation];
        
        GLKVector3 objectSpaceLightLocation = GLKMatrix3MultiplyVector3(inverseModelMatrix, worldSpaceLightLocation);
        GLKVector3 objectSpaceEyeVector = GLKMatrix3MultiplyVector3(inverseModelMatrix, worldSpaceEyeVector);
                
        [m_redundantCallsFilter updateUniform3f:m_localShader.Uniforms.LightVector
                                         withV0:objectSpaceLightLocation.x
                                         withV1:objectSpaceLightLocation.y
                                         withV2:objectSpaceLightLocation.z];

        [m_redundantCallsFilter updateUniform3f:m_localShader.Uniforms.EyeVector
                                         withV0:objectSpaceEyeVector.x
                                         withV1:objectSpaceEyeVector.y
                                         withV2:objectSpaceEyeVector.z];

    }
    
    [self enableBumpMappingVAO];
    [self drawElements];
    [self enableBumpMappingVAO];
    [self restoreWorldTransformation];
    
    return;
}

- (void) enableBumpMappingVAO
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

- (void) disableBumpMappingVAO
{
    [m_redundantCallsFilter bindVertexArrayObject:0];
}


#pragma mark -
#pragma mark Shadow Map Global Effect
- (void) drawShadowMap
{
    
    // To access some effect specific methods, we cast the global effect pointer to the desired type
    DSShadowMapEffect *smEffect = (DSShadowMapEffect*)m_globalEffect;
    
    // The node effect is set to nil since we need to render the sub-tree on the node
    // several times to obtain the shadow map effect. We will reset it to the value stored in m_globalEffect
    m_node.Effect = nil;
    
    // For each light in the node, we initialize the effect to use the correct projection/view transforms
    // used in the shadow map generation
    if ([m_node.GlobalLightsList count] != 0)
    {
        
        for (DSLight* currentLight in m_node.GlobalLightsList)
        {
            
            //...set the rendering surface to be a texture (our future shadowmap)
            [self enableOffScreenBuffer];

            //...bind the current light to the effect
            [smEffect setLight:currentLight];
            [smEffect setOverrideRendererCamera:YES];
            [smEffect addTexture:m_offscreenDepthTexture];
            
            //...the scene is rendered using the light specific projection view transform
            // this time we render tot he color buffer the dpeth info we use to compare everything
            m_useGlobalEffectShader = YES;
            m_globalEffect.CurrentRenderPass = DS_RENDER_PASS_SHADOWMAP;
            [m_node onDrawWithRenderer:self noCullEnabled:m_node.NoCull];

            // Restore rendering on the main screen
            m_useGlobalEffectShader = NO;
            [self enableOnScreenBuffer];
            [smEffect setOverrideRendererCamera:NO];
            
            // Second Pass: Render the scene using the standard shaders
            // ...all shaders suporting shadowmap will be displaying a shadow
            m_globalEffect.CurrentRenderPass = DS_RENDER_PASS_FINAL;
            [m_node onDrawWithRenderer:self noCullEnabled:m_node.NoCull];
            
            // Reset the global effect to its initial status
            [smEffect removeAllTextures];
            
            // Rebind the global effect in order to process additional lights
            m_globalEffect = smEffect;
        }
    }
    
    // The node effect is set back to shadow map once the shadow map rendering
    // passes have been completed
    m_node.Effect = m_globalEffect;
    
    smEffect = nil;
}

- (void) enableShadowMap
{
    DSTransform *MVTransform = [[DSTransform alloc] initWithIdentityMatrix];
    [MVTransform product:MVTransform by:m_globalEffect.LookAtTransform];
    [MVTransform product:MVTransform by:m_geometry.WorldTransform];
    [MVTransform product:((DSShadowMapEffect*)m_globalEffect).BiasTransform by:MVTransform];

    if (m_globalEffect.CurrentRenderPass == DS_RENDER_PASS_SHADOWMAP)
    {
        [m_globalEffect enableShader];
        
        //...bind the light POV transformation matrix
        [m_redundantCallsFilter updateUniformMatrix4f:m_globalEffect.Shader.Uniforms.BiasMatrix
                                            withCount:1
                                         useTranspose:0
                                           withValues:[((DSShadowMapEffect*)m_globalEffect).BiasTransform getHomogeneousMatrix].m];

        [m_redundantCallsFilter updateUniformMatrix4f:m_globalEffect.Shader.Uniforms.AlternateProjection
                                            withCount:1
                                         useTranspose:0
                                           withValues:m_globalEffect.ProjectionMatrix.m];

        [m_redundantCallsFilter updateUniformMatrix4f:m_globalEffect.Shader.Uniforms.AlternateModelView
                                            withCount:1
                                         useTranspose:0
                                           withValues:[MVTransform getHomogeneousMatrix].m];
        
        [m_redundantCallsFilter updateUniform1f:m_globalEffect.Shader.Uniforms.NearPlane withV0:m_globalEffect.NearPlane];
        [m_redundantCallsFilter updateUniform1f:m_globalEffect.Shader.Uniforms.FarPlane withV0:m_globalEffect.FarPlane];
        [m_redundantCallsFilter updateCullFace:GL_FRONT];
    }
    else if (m_globalEffect.CurrentRenderPass == DS_RENDER_PASS_FINAL)
    {
        // Update the local shader bound to the geometry        
        [m_redundantCallsFilter updateUniformMatrix4f:m_localShader.Uniforms.BiasMatrix
                                            withCount:1
                                         useTranspose:0
                                           withValues:[((DSShadowMapEffect*)m_globalEffect).BiasTransform getHomogeneousMatrix].m];
        
        [m_redundantCallsFilter updateUniformMatrix4f:m_localShader.Uniforms.AlternateProjection
                                            withCount:1
                                         useTranspose:0
                                           withValues:m_globalEffect.ProjectionMatrix.m];
        
        [m_redundantCallsFilter updateUniformMatrix4f:m_localShader.Uniforms.AlternateModelView
                                            withCount:1
                                         useTranspose:0
                                           withValues:[MVTransform getHomogeneousMatrix].m];
        
        [m_redundantCallsFilter updateUniform1i:m_localShader.Uniforms.ShadowsEnabled withV0:1];
        [m_redundantCallsFilter updateUniform1f:m_localShader.Uniforms.NearPlane withV0:m_globalEffect.NearPlane];
        [m_redundantCallsFilter updateUniform1f:m_localShader.Uniforms.FarPlane withV0:m_globalEffect.FarPlane];
    }
    
    
}

- (void) disableShadowMap
{
    [m_localEffect enableShader];
    [m_redundantCallsFilter updateUniform1i:m_localShader.Uniforms.ShadowsEnabled withV0:1];
}


#pragma mark - 
#pragma mark Dark and Light Map Effects
- (void) drawDarkMap
{
    if (m_allowGlobalState)
        [self setGlobalState:m_geometry.States];
    
    [self loadTextures];
    [self enableLighting];
    [self setWorldTransformation];
    [self onBeforeDrawElements];
    [self enablePixelLightingVAO];
    [self drawElements];
    [self disablePixelLightingVAO];
    [self onAfterDrawElements];
    [self restoreWorldTransformation];
    [self disableLighting];
    [self unloadTextures];
    
    return;
}

- (void) drawLightMap
{
    if (m_allowGlobalState)
        [self setGlobalState:m_geometry.States];
    
    [self loadTextures];
    [self enableLighting];
    [self setWorldTransformation];
    [self onBeforeDrawElements];
    [self enablePixelLightingVAO];
    [self drawElements];
    [self disablePixelLightingVAO];
    [self onAfterDrawElements];
    [self restoreWorldTransformation];
    [self disableLighting];
    [self unloadTextures];
    
    return;
}

#pragma mark -
#pragma mark TODO: Effects not implemented

- (void) drawEnvironmentMap { return; }

- (void) drawGlossMap { return; }

- (void) drawPlanarReflection { return; }

- (void) drawPlanarShadow { return; }

- (void) drawProjectedTexture { return; }




@end
