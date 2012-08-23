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
    return (DSSpatial*)root;
}

- (id) init
{
    if (self = [super init]) 
    {
        root = [[DSNode alloc] init];
        [self buildScene];
    }

    return self;
}

- (void) buildScene
{

    //....init light and light properties
    light = [[DSLight_New alloc] init];
    light.On = NO;
    light.Type = DS_LT_AMBIENT;
    light.LocalTransform.Translate = GLKVector3Make(0.0f, 0.0f, 0.0f);
    light.AmbientColor = GLKVector4Make(1, 0, 0, 1);
    light.SpecularColor = GLKVector4Make(1, 1, 1, 1);
    light.DiffuseColor = GLKVector4Make(1, 1, 1, 1);
    light.Intensity = 1.0;
    
    //...init dice and set dice properties
    dice = [[DSTriMesh alloc] initWithObjFile:@"dado"];
    dice.IsCachingEnabled = YES;
    dice.IsCachingStatic = YES;
    dice.LocalTransform.Translate = GLKVector3Make(0, 0, -10);
    //....create the dice material state
    DSMaterialState *diceMaterial = [[DSMaterialState alloc] init];
    diceMaterial.AmbientColor = GLKVector4Make(1, 1, 1, 1);
    diceMaterial.SpecularColor = GLKVector4Make(1, 1, 1, 1);
    diceMaterial.DiffuseColor = GLKVector4Make(1, 1, 1, 1);
    diceMaterial.EmissiveColor = GLKVector4Make(0, 0, 0, 0);
    diceMaterial.Shininess = 0.7f;
    //....attache the dice material to the dice geometry
    [dice setCurrentGlobalState:diceMaterial];
    //....create the dice controller, then attach it to the dice geometry
    DSDiceController* diceController = [[DSDiceController alloc] init];
    [dice setController:diceController];
    
    //...update the input manager with new input controllers
    DSInputManager *inputManager = [DSInputManager getInstance];
    [inputManager setController:diceController];
    
    // build scene hierarchy
    [root attachChild:dice];
    [root setLight:light];

    [diceController release];
    [diceMaterial release];
    [dice release];
    [light release];

}

- (void) dealloc
{
    [root release];
    [super dealloc];
}
@end
