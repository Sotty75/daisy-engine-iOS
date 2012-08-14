//
//  DSFogState.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalState.h"

typedef enum tag_DS_DENSITY_FUNCTION
{
    DS_DF_LINEAR,
    DS_DF_EXP,
    DS_DF_EXPSQR,
    DS_DF_QUANTYITY
}
DS_DENSITY_FUNCTION;

typedef enum tag_DS_APPLY_FUNCTION
{
    DS_AF_PER_VERTEX,
    DS_AF_PER_PIXEL,
    DS_AF_QUANTYITY
}
DS_APPLY_FUNCTION;


@interface DSFogState : DSGlobalState
{
    BOOL m_enabled;
    GLfloat m_start;
    GLfloat m_end;
    GLfloat m_density;
    GLKVector4 m_color;
    DS_DENSITY_FUNCTION m_densityFunction;
    DS_APPLY_FUNCTION m_applyFunction;
}

@property (nonatomic, assign) BOOL Enabled;
@property (nonatomic, assign) GLfloat Start;
@property (nonatomic, assign) GLfloat End;
@property (nonatomic, assign) GLfloat Density;
@property (nonatomic, assign) GLKVector4 Color;
@property (nonatomic, assign) DS_DENSITY_FUNCTION DensityFunction;
@property (nonatomic, assign) DS_APPLY_FUNCTION ApplyFunction;


@end
