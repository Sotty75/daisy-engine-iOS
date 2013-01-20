//
//  DSGlobalEffect.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSEffect.h"
#import "DSTransform.h"

@interface DSGlobalEffect : DSEffect
{
    GLboolean m_overrideRendererCamera;
    GLKMatrix4 m_projectionMatrix;
    DSTransform *m_lookAtTransform;
    GLfloat m_viewPortOriginX;
    GLfloat m_viewPortOriginY;
    GLfloat m_viewPortWidth;
    GLfloat m_viewPortHeight;
}

@property (nonatomic, readwrite) GLKMatrix4 ProjectionMatrix;
@property (nonatomic, retain) DSTransform *LookAtTransform;
@property (nonatomic, readwrite) GLfloat ViewPortOriginX;
@property (nonatomic, readwrite) GLfloat ViewPortOriginY;
@property (nonatomic, readwrite) GLfloat ViewPortWidth;
@property (nonatomic, readwrite) GLfloat ViewPortHeight;

- (id) initWithEffect:(DSGlobalEffect*)sourceEffect;
- (DSGlobalEffect*) clone;

@end
