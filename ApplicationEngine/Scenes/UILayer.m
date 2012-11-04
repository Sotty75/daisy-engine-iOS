//
//  Chapter6Scene.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "UILayer.h"

@implementation UILayer 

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
    
    DSTexture *sprite = [[DSTexture alloc] initWithImage:@"Sprite_Numbers_64" usingFormat:DS_FORMAT_PVR];
    m_quadTest = [[DS2DQuad alloc] initWithTexture:sprite origin:CGPointMake(0, 0) width:1 height:1];
    [m_quadTest.LocalTransform setTranslateTransform:GLKVector3Make(0, 0, -10)];
    
    DSLightController* lightController = [[DSLightController alloc] init];
    lightController.Frequency = 0.1;
    [m_light setController:lightController];

    // build scene hierarchy
    [m_root attachChild:m_quadTest];
    
    // attach lights to scene
    [m_quadTest setLight:m_light];
    
    [lightController release];
    [sprite release];
    [m_quadTest release];
}

- (void) dealloc
{
    [m_root release];
    [super dealloc];
}
@end
