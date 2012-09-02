//
//  DSProjectedTextureEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSProjectedTextureEffect.h"

@implementation DSProjectedTextureEffect

- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_PROJECTED_TEXTURE;
        
        m_drawEffectSelector = @selector(drawProjectedTexture);
    }
    
    return self;
}


@end
