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
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    
    m_casualFont = [[DSFontLoader getInstance] CreateMapFromFntFile:@"Casual-hd"];
    m_verdanaFont = [[DSFontLoader getInstance] CreateMapFromFntFile:@"Verdana"];
    
    
    m_workInProgessLabel =[[DS2DString alloc] initWithString:@"- work in progress -"
                                                usingFontMap:m_verdanaFont
                                              withAlignement:DS_STRING_CENTER_ALIGNED];
    
    [m_workInProgessLabel setPositionCoordX:settings.ScreenWidth/2 CoordY:settings.ScreenHeight * 0.03];
    [m_workInProgessLabel setRotationByAngle:0];
    [m_workInProgessLabel setScale:1.0];
    [m_workInProgessLabel setAlpha:1.0];
    
    m_titleLabel =[[DS2DString alloc] initWithString:@"TOUCH TENNIS"
                                        usingFontMap:m_verdanaFont
                                      withAlignement:DS_STRING_CENTER_ALIGNED];
    
    [m_titleLabel setPositionCoordX:settings.ScreenWidth/2 CoordY:settings.ScreenHeight * 0.06];
    [m_titleLabel setRotationByAngle:0];
    [m_titleLabel setScale:1.0];
    [m_titleLabel setAlpha:1.0];
        
    DSTexture *sprite = [[DSTexture alloc] initWithImage:@"daisy_logo" usingFormat:DS_FORMAT_PNG];
    m_daisyLogo = [[DS2DQuad alloc] initWithTexture:sprite origin:CGPointMake(0, 0) width:1 height:1];
    [m_daisyLogo setPositionCoordX:690 CoordY:80];
    [m_daisyLogo setScale:1.0];
    [m_daisyLogo setAlpha:0.3];
    
    // build scene hierarchy
    [m_root attachChild:m_daisyLogo];
    [m_root attachChild:m_workInProgessLabel];
    [m_root attachChild:m_titleLabel];
    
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
