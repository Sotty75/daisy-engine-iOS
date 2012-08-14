//
//  DSEffect.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/23/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSEffect.h"

@implementation DSEffect

@synthesize ColorRGBs = m_colorRGBs;
@synthesize ColorRGBAs = m_colorRGBAs;
@synthesize Textures = m_textures;
@synthesize UVs = m_UVs;

- (void) draw
{
    return;
}


// Create a clone of the effect, which shares the same colors and textures of the 
// original effect
- (DSEffect*) clone
{
    DSEffect *clonedEffect = [[[DSEffect alloc] init] autorelease];

    clonedEffect.ColorRGBs = self.ColorRGBs;
    clonedEffect.ColorRGBAs = self.ColorRGBAs;
    clonedEffect.Textures = self.Textures;
    clonedEffect.UVs = self.UVs;
    
    return clonedEffect;
}

@end
