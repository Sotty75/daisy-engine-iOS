//
//  DSEnvironmentMapEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSEnvironmentMapEffect.h"

@implementation DSEnvironmentMapEffect

- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_ENVIRONMENT_MAP;
        m_drawEffectSelector = @selector(drawEnvironmentMap);
    }
    
    return self;
}


@end
