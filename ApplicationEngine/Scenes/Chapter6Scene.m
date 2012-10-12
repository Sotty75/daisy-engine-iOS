//
//  Chapter6Scene.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "Chapter6Scene.h"

@implementation Chapter6Scene 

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
    m_earthNode = [[DSNode alloc] init];
    m_moonNode = [[DSNode alloc] init];
    [m_earthNode.LocalTransform setTranslateTransform:GLKVector3Make(0, 0, -9)];
    [m_moonNode.LocalTransform setTranslateTransform:GLKVector3Make(2, 0, 0)];

    //....init light and light properties
    m_light = [[DSLight_New alloc] init];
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
    m_earthMesh = [[DSTriMesh alloc] initWithObjFile:@"earth_nasa" applyTexture:YES];
    m_earthMesh.IsCachingStatic = YES;
    //....create the dice material state
    DSMaterialState *earthMaterial = [[DSMaterialState alloc] init];
    earthMaterial.AmbientColor = GLKVector4Make(0.55, 0.55, 0.55, 1);
    earthMaterial.SpecularColor = GLKVector4Make(0.7, 0.7, 0.7, 1);
    earthMaterial.DiffuseColor = GLKVector4Make(0.5, 0.5, 0.5, 1);
    earthMaterial.EmissiveColor = GLKVector4Make(0, 0, 0, 0);
    earthMaterial.Shininess = 0.5f;
    [m_earthMesh setCurrentGlobalState:earthMaterial];
    [m_earthMesh.LocalTransform setUniformScaleTransform:0.9];
    
    //...create the bump map effect
    DSEffect *sourceEffect = m_earthMesh.Effect;
    GLfloat *uvPointer = [[sourceEffect.TexturesUVs objectAtIndex:0] pointerValue];
    GLint uvArraySize = [[sourceEffect.TexturesUVsArraySize objectAtIndex:0] intValue];
    DSBumpMapEffect *diceBumpMap = [[DSBumpMapEffect alloc] initWithPrimaryImage:@"earthTextureNASA" withUVs:uvPointer withNormalMap:@"earthTextureNASA_NRM" withNormalUVs:uvPointer withArraySize:uvArraySize usingFormat:DS_FORMAT_PVR];
    diceBumpMap.Light = m_light;
    [m_earthMesh setEffect:diceBumpMap];
    [diceBumpMap release];
    
    //...init dice and set dice properties
    m_moonMesh = [[DSTriMesh alloc] initWithObjFile:@"moon" applyTexture:YES];
    m_moonMesh.IsCachingStatic = YES;
    DSMaterialState *moonMaterial = [[DSMaterialState alloc] init];
    moonMaterial.AmbientColor = GLKVector4Make(0.2, 0.2, 0.2, 1);
    moonMaterial.SpecularColor = GLKVector4Make(0.01, 0.01, 0.01, 1);
    moonMaterial.DiffuseColor = GLKVector4Make(0.1, 0.1, 0.1, 1);
    moonMaterial.EmissiveColor = GLKVector4Make(0, 0, 0, 0);
    moonMaterial.Shininess = 0.0f;
    [m_moonMesh setCurrentGlobalState:moonMaterial];
    [m_moonMesh.LocalTransform setUniformScaleTransform:0.07];
    
    //...create the bump map effect
    DSEffect *moonTextureEffect = m_moonMesh.Effect;
    GLfloat *uvPointer1 = [[moonTextureEffect.TexturesUVs objectAtIndex:0] pointerValue];
    GLint uvArraySize1 = [[moonTextureEffect.TexturesUVsArraySize objectAtIndex:0] intValue];

    
    DSBumpMapEffect *moonBumbMap= [[DSBumpMapEffect alloc] initWithPrimaryImage:@"moon-4k" withUVs:uvPointer1
                                                                   withNormalMap:@"moon-4k_NRM" withNormalUVs:uvPointer1
                                                                   withArraySize:uvArraySize1
                                                                     usingFormat:DS_FORMAT_PVR];
    moonBumbMap.Light = m_light;
    [m_moonMesh setEffect:moonBumbMap];
    [moonBumbMap release];
    
    
    //....create the dice controller, then attach it to the dice geometry
    DSDiceController* diceController = [[DSDiceController alloc] init];
    [m_earthNode setController:diceController];

    DSLightController* lightController = [[DSLightController alloc] init];
    lightController.Frequency = 0.1;
    [m_light setController:lightController];
    
    DSPlanetRotationController *planet1Controller = [[DSPlanetRotationController alloc] init];
    planet1Controller.Frequency = 0.3;
    [m_moonMesh setController:planet1Controller];

    DSPlanetRotationController *planet2Controller = [[DSPlanetRotationController alloc] init];
    planet2Controller.Frequency = -0.01;
    [m_earthMesh setController:planet2Controller];

    DSPlanetRevolutionController *planetRevController = [[DSPlanetRevolutionController alloc] init];
    planetRevController.Frequency = 0.08;
    planetRevController.Distance = 1.8;
    [m_moonNode setController:planetRevController];
    
    //...update the input manager with new input controllers
    DSInputManager* inputManager = [DSInputManager getInstance];
    [inputManager setController:diceController];
    
    // build scene hierarchy
    [m_root attachChild:m_earthNode];
    
    // attach lights to scene
    [m_earthNode setLight:m_light];
    
    // attach geometries
    [m_earthNode attachChild:m_earthMesh];
    [m_earthNode attachChild:m_moonNode];
    [m_moonNode attachChild:m_moonMesh];
    
    [diceController release];
    [earthMaterial release];
    [lightController release];
    [m_moonMesh release];
    [m_earthMesh release];
    [m_light release];

}

- (void) dealloc
{
    [m_root release];
    [super dealloc];
}
@end
