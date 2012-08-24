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

    //....init light and light properties
    m_light = [[DSLight_New alloc] init];
    m_light.On = YES;
    m_light.Type = DS_LT_DIRECTIONAL;
    [m_light setLocation:GLKVector3Make(-100, 200, 100)];
    [m_light setAxesDirection:GLKVector3Make(0, 0, -1) up:GLKVector3Make(0, 1, 0) right:GLKVector3Make(1, 0, 0)];
    m_light.AmbientColor = GLKVector4Make(1, 0, 0, 1);
    m_light.SpecularColor = GLKVector4Make(1, 1, 1, 1);
    m_light.DiffuseColor = GLKVector4Make(1, 1, 1, 1);
    m_light.SpotCutoff = 10;
    m_light.SpotExponent = 3;
    m_light.Intensity = 0.8;
    
    //...init dice and set dice properties
    m_dice = [[DSTriMesh alloc] initWithObjFile:@"micronapalmv2"];
    m_dice.IsCachingEnabled = NO;
    m_dice.IsCachingStatic = YES;
    m_dice.LocalTransform.Translate = GLKVector3Make(0, 0, -10);
    //....create the dice material state
    DSMaterialState *diceMaterial = [[DSMaterialState alloc] init];
    diceMaterial.AmbientColor = GLKVector4Make(1, 1, 1, 1);
    diceMaterial.SpecularColor = GLKVector4Make(1, 1, 1, 1);
    diceMaterial.DiffuseColor = GLKVector4Make(1, 1, 1, 1);
    diceMaterial.EmissiveColor = GLKVector4Make(0, 0, 0, 0);
    diceMaterial.Shininess = 0.7f;
    //....attache the dice material to the dice geometry
    [m_dice setCurrentGlobalState:diceMaterial];
    //....create the dice controller, then attach it to the dice geometry
    DSDiceController* diceController = [[DSDiceController alloc] init];
    [m_dice setController:diceController];
    
    //...update the input manager with new input controllers
    DSInputManager *inputManager = [DSInputManager getInstance];
    [inputManager setController:diceController];
    
    // build scene hierarchy
    [m_root attachChild:m_dice];
    [m_root setLight:m_light];

    [diceController release];
    [diceMaterial release];
    [m_dice release];
    [m_light release];

}

- (void) dealloc
{
    [m_root release];
    [super dealloc];
}
@end
