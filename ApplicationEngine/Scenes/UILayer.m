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
    
    m_casualFont = [[DSFontLoader getInstance] CreateMapFromFntFile:@"Casual-hd"];
     
    m_testString_one =[[DS2DString alloc] initWithString:@"XYZ" usingFontMap:m_casualFont];
    [m_testString_one setPositionCoordX:60 CoordY:200];
    [m_testString_one setRotationByAngle:0];
    [m_testString_one setScale:1.0];
    [m_testString_one setAlpha:1.0];
    
    
    m_testString_two =[[DS2DString alloc] initWithString:@"Il Mio nome e' Paolo" usingFontMap:m_casualFont];
    [m_testString_two setPositionCoordX:60 CoordY:170];
    [m_testString_two setRotationByAngle:0];
    [m_testString_two setScale:1.0];
    [m_testString_two setAlpha:1.0];


    m_testString_three =[[DS2DString alloc] initWithString:@"12=34=567890" usingFontMap:m_casualFont];
    [m_testString_three setPositionCoordX:60 CoordY:140];
    [m_testString_three setRotationByAngle:0];
    [m_testString_three setScale:1.0];
    [m_testString_three setAlpha:1.0];
    
    
    DSTexture *sprite = [[DSTexture alloc] initWithImage:@"Sprite_Alpha" usingFormat:DS_FORMAT_PNG];
    m_quadTest = [[DS2DQuad alloc] initWithTexture:sprite origin:CGPointMake(0, 0) width:1 height:1];
    [m_quadTest setPositionCoordX:670 CoordY:100];
    [m_quadTest setRotationByAngle:45];
    [m_quadTest setScale:0.5];
    [m_quadTest setAlpha:1.0];
    
    // build scene hierarchy
    [m_root attachChild:m_quadTest];
    [m_root attachChild:m_testString_one];
    [m_root attachChild:m_testString_two];
    [m_root attachChild:m_testString_three];

    [sprite release];
    [m_quadTest release];
}

- (void) dealloc
{
    [m_root release];
    [m_casualFont release];
    
    [super dealloc];
}
@end
