//
//  DSGlobalEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalEffect.h"

@implementation DSGlobalEffect

@synthesize OverrideRendererCamera = m_overrideRendererCamera;
@synthesize ProjectionMatrix = m_projectionMatrix;
@synthesize LookAtTransform = m_lookAtTransform;
@synthesize ViewPortOriginX = m_viewPortOriginX;
@synthesize ViewPortOriginY = m_viewPortOriginY;
@synthesize ViewPortWidth = m_viewPortWidth;
@synthesize ViewPortHeight = m_viewPortHeight;

//...initialization methods
- (id) init
{
    if (self = [super init])
    {
        //..global effect settings
        m_overrideRendererCamera = NO;
        m_viewPortOriginX = 0;
        m_viewPortOriginY = 0;
        m_viewPortWidth = [DSGlobalSettings getInstance].RenderTextureWidth;
        m_viewPortHeight = [DSGlobalSettings getInstance].RenderTextureWidth;
        
        m_projectionMatrix = GLKMatrix4Identity;
        m_lookAtTransform = [[DSTransform alloc] initWithIdentityMatrix];
    }
    
    return self;
}

- (id) initWithEffect:(DSGlobalEffect*)sourceEffect
{
    if (self = [super initWithEffect:(DSEffect*)sourceEffect])
    {
        //..global effect settings
        m_overrideRendererCamera = sourceEffect->m_overrideRendererCamera;
        m_projectionMatrix = sourceEffect->m_projectionMatrix;
        m_lookAtTransform = [[DSTransform alloc] initWithTransformation:sourceEffect->m_lookAtTransform];
        
        m_viewPortOriginX = sourceEffect->m_viewPortOriginX;
        m_viewPortOriginY = sourceEffect->m_viewPortOriginY;
        m_viewPortWidth = sourceEffect->m_viewPortWidth;
        m_viewPortHeight = sourceEffect->m_viewPortHeight;
    }
    
    return self;
}

- (void) dealloc
{
    [m_lookAtTransform release];
    
    [super dealloc];
}

- (DSGlobalEffect*) clone
{
    DSGlobalEffect *newEffect = (DSGlobalEffect*)[super clone];
    
    newEffect->m_overrideRendererCamera = m_overrideRendererCamera;
    newEffect->m_projectionMatrix = m_projectionMatrix;
    newEffect->m_lookAtTransform = [[DSTransform alloc] initWithTransformation:m_lookAtTransform];

    return newEffect;
}


@end
