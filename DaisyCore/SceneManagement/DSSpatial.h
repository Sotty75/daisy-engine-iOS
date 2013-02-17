//
//  DSSpatial.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/30/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSObject.h"
#import "DSTransform.h"
#import "DSGlobalState.h"
#import "DSEffect.h"
#import "DSStack.h"
#import "DSRenderer.h"
#import "DSSphereBoundingVolume.h"

@class DSLight;
@class DSCamera_New;

@interface DSSpatial : DSObject
{
    // Scene Hierichy info
    DSSpatial *m_parent;
    
    // Geometric Status Info
    DSSphereBoundingVolume *m_WorldBound;
    DSTransform *m_localTransform;
    DSTransform *m_worldTransform;
    BOOL m_WorldIsCurrent;
    BOOL m_WorldBoundIsCurrent;
    BOOL m_ForceCull;
    BOOL m_noCull;
    
    // Global States list attached to the current node, used as an input during the render state update
    NSMutableArray *m_globalStatesList;
    
    // Lights list attached to the node, used as an input during the render state update
    NSMutableArray *m_lightsList;
    
    // Effect
    NSMutableArray *m_effectsList;
    DSEffect *m_effect;
}


@property (nonatomic, strong) DSSpatial* Parent;
@property (nonatomic, strong) DSTransform* LocalTransform;
@property (nonatomic, strong) DSTransform* WorldTransform;
@property (nonatomic, strong) DSSphereBoundingVolume* WorldBound;
@property (nonatomic, strong) DSEffect* Effect;
@property (nonatomic, strong) NSMutableArray* GlobalStatesList;
@property (nonatomic, strong) NSMutableArray* GlobalLightsList;
@property (nonatomic, assign) BOOL WorldIsCurrent;
@property (nonatomic, assign) BOOL WorldBoundIsCurrent;
@property (nonatomic, assign) BOOL ForceCull;
@property (nonatomic, assign) BOOL NoCull;

// Initialization methods
- (id) init;

// Scene Traversal Management Methods
- (void) updateGeometryStateWithTime:(double)appTime isInitiator:(BOOL)isInitiator;
- (void) updateBS;
- (void) updateWorldDataWithTime:(double)appTime;
- (void) updateWorldBound;
- (void) propagateBoundToRoot;

// Global State management methods
- (void) setCurrentGlobalState:(DSGlobalState*)state;
- (DSGlobalState*) getCurrentGlobalStateForType:(DSGlobalStateType)type;
- (void) removeCurrentGlobalStateForType:(DSGlobalStateType)type;
- (void) removeAllCurrentGlobalStates;

// Lights array management methods
- (void) setLight:(DSLight*)light;
- (GLint) getLightQuantity;
- (DSLight*) getLightAtIndex:(GLint)index;
- (void) removeLight:(DSLight*)light;
- (void) removeAllLights;

// Effects management methods
- (void) replaceEffectWith:(DSEffect *)Effect;

// Render state update
- (void) updateRenderState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack;
- (void) propagateStateFromRoot:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack;
- (void) pushState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack;
- (void) popState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack;
- (void) applyRenderState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack;

// Draw Scene Methods
- (void) onDrawWithRenderer:(DSRenderer*)renderer noCullEnabled:(BOOL)noCull;
- (void) drawWithRenderer:(DSRenderer*)renderer noCullEnabled:(BOOL)noCull;

// Cache Scene Methods
- (void) onCacheWithRenderer:(DSRenderer*)renderer;
- (void) cacheWithRenderer:(DSRenderer*)renderer;

@end