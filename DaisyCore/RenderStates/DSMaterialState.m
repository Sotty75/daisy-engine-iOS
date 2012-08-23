//
//  DSMaterialState.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSMaterialState.h"

@implementation DSMaterialState

@synthesize EmissiveColor = m_emissiveColor;
@synthesize AmbientColor = m_ambientColor;
@synthesize DiffuseColor = m_diffuseColor;
@synthesize SpecularColor = m_specularColor;
@synthesize Shininess = m_shininess;

- (DSGlobalStateType) getGlobalStateType
{
    return DS_GLOBALSTATE_MATERIAL;
}


@end
