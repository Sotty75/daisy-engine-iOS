//
//  DSDebugEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/23/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSDebugEffect.h"

@implementation DSDebugEffect

- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_DEBUG;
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
    m_shader = [[DSUniformColorShader alloc] init];
    
    return;
}


@end
