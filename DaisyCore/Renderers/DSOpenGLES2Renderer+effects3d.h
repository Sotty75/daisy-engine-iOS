//
//  DSOpenGLES2Renderer+effects3d.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/31/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSOpenGLES2Renderer.h"

@interface DSOpenGLES2Renderer (effects3d)

// Pixel Lighting Rendering Selectors
- (void) enablePixelLightingVAO;
- (void) disablePixelLightingVAO;
- (void) drawPixelLighting;

// Bump Mapping Rendering Selectors
- (void) enableBumpMappingVAO;
- (void) drawBumpMap;
- (void) disableBumpMappingVAO;

// Shadow Map Rendering Selectors
- (void) drawShadowMap;
- (void) enableShadowMap;
- (void) disableShadowMap;

@end
