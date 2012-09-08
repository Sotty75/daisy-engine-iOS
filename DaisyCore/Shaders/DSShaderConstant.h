//
//  DSShaderConstant.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/4/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSObject.h"

typedef enum tag_DSStateConstant
{
    DS_SC_TRANSFORM_M,
    DS_SC_TRANSFORM_P,
    DS_SC_TRANSFORM_MV,
    DS_SC_TRANSFORM_MVP,
    DS_SC_CAMERA_POSITION,
    DS_SC_CAMERA_DIRECTION,
    DS_SC_CAMERA_UP,
    DS_SC_CAMERA_RIGHT,
    DS_SC_MATERIAL_EMISSIVE,
    DS_SC_MATERIAL_AMBIENT,
    DS_SC_MATERIAL_DIFFUSE,
    DS_SC_MATERIAL_SPECULAR,
    DS_SC_MATERIAL_SHININESS,
    DS_SC_LIGHT_POSITION,
    DS_SC_LIGHT_DIRECTION,
    DS_SC_LIGHT_AMBIENT,
    DS_SC_LIGHT_DIFFUSE,
    DS_SC_LIGHT_SPECULAR,
    DS_SC_LIGHT_SPOTCUTOFF,
    DS_SC_LIGHT_ATTENPARAMS,
    DS_SC_NUMERICAL_CONSTANT,
    DS_SC_QUANTITY,
    DS_SC_USERDEFINED
}
DSStateConstant;

typedef enum tag_DSStateConstantOption
{
    DS_SCO_NONE = -1,
    DS_SCO_MATRIX = 0,
    DS_SCO_TRANSPOSE = 1,
    DS_SCO_INVERSE = 2,
    DS_SCO_INVERSE_TRANSPOSE = 3,
    DS_SCO_LIGHT0 = 0,
    DS_SCO_LIGHT1 = 1,
    DS_SCO_LIGHT2 = 2,
    DS_SCO_LIGHT3 = 3,
    DS_SCO_LIGHT4 = 4,
    DS_SCO_LIGHT5 = 5,
    DS_SCO_LIGHT6 = 6,
    DS_SCO_LIGHT7 = 7
}
DSStateConstantOption;

@interface DSShaderConstant : DSObject
{
    DSStateConstant m_type;
    DSStateConstantOption m_option;
    
@public    
    GLfloat *m_data;
}

@property (nonatomic, readwrite) DSStateConstant Type;
@property (nonatomic, readwrite) DSStateConstantOption Option;

@end
