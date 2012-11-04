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
    DSTexture *sprite = [[DSTexture alloc] initWithImage:@"Sprite_Alpha" usingFormat:DS_FORMAT_PNG];
    m_quadTest = [[DS2DQuad alloc] initWithTexture:sprite origin:CGPointMake(0, 0) width:1 height:1];
    [m_quadTest setPositionCoordX:670 CoordY:100];
    [m_quadTest setRotationByAngle:45];
    [m_quadTest setScale:0.5];
    [m_quadTest setAlpha:1.0];
    
    // build scene hierarchy
    [m_root attachChild:m_quadTest];
    
    [sprite release];
    [m_quadTest release];
}

- (void) dealloc
{
    [m_root release];
    [super dealloc];
}
@end
