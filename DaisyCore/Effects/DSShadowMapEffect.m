//
//  DSShadowMapEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/24/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSShadowMapEffect.h"
#import "DSGlobalSettings.h"
#import "DSOpenGLES2Renderer+effects3d.h"

@implementation DSShadowMapEffect

@synthesize BiasTransform = m_biasTransform;

#pragma mark -
#pragma mark Effec Management Methods
- (void) setLight:(DSLight*)light
{
    // Take matri transform info from the current light
    m_projectionMatrix = light.ProjectionMatrix;
    [m_lookAtTransform makeFromHomogeneousMatrix:light.LookAtMatrix];
    
    // Initialize the biasing matrix
    [m_biasTransform makeFromHomogeneousMatrix:GLKMatrix4Make(0.5, 0.0, 0.0, 0.0,
                                                              0.0, 0.5, 0.0, 0.0,
                                                              0.0, 0.0, 0.5, 0.0,
                                                              0.5, 0.5, 0.5, 1.0)];
    
    // Set Far/Near Planes
    self.NearPlane = light.NearPlane;
    self.FarPlane = light.FarPlane;
    
    return;
}

#pragma mark -
#pragma mark Initialization / Release Methods
- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_SHADOW_MAP;
        m_drawEffectSelector = @selector(drawShadowMap);
        m_onBeforeDrawElementsSelector = @selector(enableShadowMap);
        m_onAfterDrawElementsSelector = @selector(disableShadowMap);
        
        m_biasTransform = [[DSTransform alloc] initWithIdentityMatrix];
    }
    
    return self;
}

- (void) dealloc
{
    [m_shader release];
    [m_biasTransform release];
    
    [super dealloc];
}

- (void) initializeShader
{
    //...initialize the shader program of the effect
    m_shader = [[DSShadowMapShader alloc] init];
    return;
}


@end
