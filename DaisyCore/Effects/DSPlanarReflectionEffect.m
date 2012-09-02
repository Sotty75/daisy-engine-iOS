//
//  DSPlanarReflectionEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSPlanarReflectionEffect.h"

@implementation DSPlanarReflectionEffect

- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_PLANAR_REFLECTION;
        
        m_drawEffectSelector = @selector(drawPlanarReflection);
    }
    
    return self;
}


@end
