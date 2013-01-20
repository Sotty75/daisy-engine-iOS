//
//  DSShadowMapEffect.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/24/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalEffect.h"
#import "DSLight.h"


@interface DSShadowMapEffect : DSGlobalEffect
{
    DSTransform *m_biasTransform;
}

@property (nonatomic, retain) DSTransform *BiasTransform;

- (void) setLight:(DSLight*)light;


@end
