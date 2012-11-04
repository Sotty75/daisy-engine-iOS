//
//  Chapter6Scene.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "LightMaps.h"

@implementation LightMaps

- (void) render
{
}

- (DSSpatial *) getRootNode
{
    return (DSSpatial*)m_root;
}

- (id) init
{
    if (self = [super init])
    {
        m_root = [[DSNode alloc] init];
        [self buildScene];
    }
    
    return self;
}

- (void) buildScene
{
    m_wallNode = [[DSNode alloc] init];
    [m_wallNode.LocalTransform setTranslateTransform:GLKVector3Make(0, 0, -9)];
    
    //....init light and light properties
    m_light = [[DSLight alloc] init];
    m_light.On = YES;
    m_light.Type = DS_LT_POINT;
    [m_light setLocation:GLKVector3Make(50, 50, 0)];
    [m_light setAxesDirection:GLKVector3Make(0, 0, -1) up:GLKVector3Make(0, 1, 0) right:GLKVector3Make(1, 0, 0)];
    m_light.AmbientColor = GLKVector4Make(0.5, 0.5, 1, 1);
    m_light.SpecularColor = GLKVector4Make(0.5, 0.5, 1, 1);
    m_light.DiffuseColor = GLKVector4Make(0.5, 1, 0.5, 1);
    m_light.SpotCutoff = 10;
    m_light.SpotExponent = 3;
    m_light.Intensity = 0.5;
    
    //...init dice and set dice properties
    m_wallMesh = [[DSTriMesh alloc] initWithObjFile:@"wall" applyTexture:YES];

    m_wallMesh.IsCachingStatic = YES;
    //....create the dice material state
    DSMaterialState *wallMaterial = [[DSMaterialState alloc] init];
    wallMaterial.AmbientColor = GLKVector4Make(0.4, 0.4, 0.4, 1);
    wallMaterial.SpecularColor = GLKVector4Make(0.3, 0.3, 0.3, 1);
    wallMaterial.DiffuseColor = GLKVector4Make(0.4, 0.4, 0.4, 1);
    wallMaterial.EmissiveColor = GLKVector4Make(0, 0, 0, 0);
    wallMaterial.Shininess = 0.2f;
    [m_wallMesh setCurrentGlobalState:wallMaterial];
    [m_wallMesh.LocalTransform setUniformScaleTransform:2];
    
    //...create the bump map effect
    
    DSEffect *sourceEffect = m_wallMesh.Effect;
    GLfloat *uvPointer = [[sourceEffect.TexturesUVs objectAtIndex:0] pointerValue];
    GLint uvArraySize = [[sourceEffect.TexturesUVsArraySize objectAtIndex:0] intValue];

    DSLightMapEffect *wallMap = [[DSLightMapEffect alloc] initWithPrimaryImage:@"wall" withUVs:uvPointer withSecondaryImage:@"wall_light" withMapUVs:uvPointer withArraySize:uvArraySize usingFormat:DS_FORMAT_PVR];
    [m_wallMesh setEffect:wallMap];
    [wallMap release];
    
    //....create the dice controller, then attach it to the dice geometry
    DSDiceController* diceController = [[DSDiceController alloc] init];
    [m_wallNode setController:diceController];
    
    DSLightController* lightController = [[DSLightController alloc] init];
    lightController.Frequency = 0.1;
    [m_light setController:lightController];
    
    //...update the input manager with new input controllers
    DSInputManager* inputManager = [DSInputManager getInstance];
    [inputManager setController:diceController];
    
    // build scene hierarchy
    [m_root attachChild:m_wallNode];
    
    // attach lights to scene
    [m_root setLight:m_light];
    
    // attach geometries
    [m_wallNode attachChild:m_wallMesh];
    
    [diceController release];
    [wallMaterial release];
    [lightController release];
    
}

- (void) dealloc
{
    [m_wallMesh release];
    [m_light release];
    [m_wallNode release];
    [m_root release];
    [super dealloc];
}
@end
