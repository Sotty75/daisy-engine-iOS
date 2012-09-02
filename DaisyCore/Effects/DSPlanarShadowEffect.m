//
//  DSPlanarShadowEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSPlanarShadowEffect.h"

@implementation DSPlanarShadowEffect

- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_PLANAR_SHADOW;
        
        m_drawEffectSelector = @selector(drawPlanarShadow);
    }
    
    return self;
}


@end
