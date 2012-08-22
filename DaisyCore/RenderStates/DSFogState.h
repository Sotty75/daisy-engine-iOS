//
//  DSFogState.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalState.h"

typedef enum tag_DS_FOG_MODE
{
    DS_FOG_MODE_LINEAR,
    DS_FOG_MODE_EXP,
    DS_FOG_MODE_EXPSQR,
    DS_FOG_MODE_QUANTYITY
}
DS_FOG_MODE;

typedef enum tag_DS_APPLY_FUNCTION
{
    DS_AF_PER_VERTEX,
    DS_AF_PER_PIXEL,
    DS_AF_QUANTYITY
}
DS_APPLY_FUNCTION;

typedef enum tag_DS_FOG_HINT
{
    DS_FOG_DONT_CARE,
    DS_FOG_NICEST,
    DS_FOG_FASTEST
}
DS_FOG_HINT;


@interface DSFogState : DSGlobalState
{
    BOOL m_enabled;
    GLfloat m_start;
    GLfloat m_end;
    GLfloat m_density;
    GLKVector4 m_color;
    DS_FOG_MODE m_fogMode;
    DS_APPLY_FUNCTION m_applyFunction;
    DS_FOG_HINT m_hint;
}

@property (nonatomic, assign) BOOL Enabled;
@property (nonatomic, assign) GLfloat Start;
@property (nonatomic, assign) GLfloat End;
@property (nonatomic, assign) GLfloat Density;
@property (nonatomic, assign) GLKVector4 Color;
@property (nonatomic, assign) DS_FOG_MODE Mode;
@property (nonatomic, assign) DS_APPLY_FUNCTION ApplyFunction;
@property (nonatomic, assign) DS_FOG_HINT Hint;


@end
