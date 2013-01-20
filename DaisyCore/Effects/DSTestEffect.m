//
//  DSTestEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 1/11/13.
//  Copyright (c) 2013 Sotty Systems. All rights reserved.
//

#import "DSTestEffect.h"

@implementation DSTestEffect

- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_TEST;
    }
    
    return self;
}

- (void) dealloc
{
    [m_shader release];
    [super dealloc];
}

- (void) initializeShader
{
    //...initialize the shader program of the effect
    m_shader = [[DSTestShader alloc] init];
    
    return;
}

@end
