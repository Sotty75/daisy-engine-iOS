//
//  DSMaterialState.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalState.h"

@interface DSMaterialState : DSGlobalState
{
    GLKVector4 m_emissiveColor;
    GLKVector4 m_ambientColor;
    GLKVector4 m_diffuseColor;
    GLKVector4 m_specularColor;
    GLfloat m_shininess;
}

@property (nonatomic, assign) GLKVector4 EmissiveColor;
@property (nonatomic, assign) GLKVector4 AmbientColor;
@property (nonatomic, assign) GLKVector4 DiffuseColor;
@property (nonatomic, assign) GLKVector4 SpecularColor;
@property (nonatomic, assign) GLfloat Shininess;

@end
