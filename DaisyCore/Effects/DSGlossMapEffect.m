//
//  DSGlossMapEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlossMapEffect.h"

@implementation DSGlossMapEffect

- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_GLOSS_MAP;
        
        m_drawEffectSelector = @selector(drawGlossMap);
    }
    
    return self;
}

@end
