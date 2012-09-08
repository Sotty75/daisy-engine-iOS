//
//  DSFragmentShader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/4/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSFragmentShader.h"

@implementation DSFragmentShader

- (DSShaderType) getShaderType
{
    return DS_ST_FRAGMENT_SHADER;
}

- (id) init
{
    if (self = [super init])
    {
    }
    
    return self;
}

@end
