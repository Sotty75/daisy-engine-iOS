//
//  DSAlphaState.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalState.h"

// Alpha Source Blend Factor
typedef enum tag_DS_SRC_BLEND_FACTOR
{
    DS_SBF_ZERO,
    DS_SBF_ONE,
    DS_SBF_SRC_ALPHA,
    DS_SBF_ONE_MINUS_SRC_ALPHA,
    DS_SBF_DEST_ALPHA,
    DS_SBF_ONE_MINUS_DEST_ALPHA,
    DS_SBF_SRC_COLOR,
    DS_SBF_DST_COLOR,
    DS_SBF_ONE_MINUS_SRC_COLOR,
    DS_SBF_ONE_MINUS_DEST_COLOR,
    DS_SBF_ALPHA_SATURATE,
    DS_SBF_QUANTITY
}
DS_SRC_BLEND_FACTOR;

// Alpha Destination Blend Factor
typedef enum tag_DS_DST_BLEND_FACTOR
{
    DS_DBF_ZERO,
    DS_DBF_ONE,
    DS_DBF_SRC_ALPHA,
    DS_DBF_ONE_MINUS_SRC_ALPHA,
    DS_DBF_DEST_ALPHA,
    DS_DBF_ONE_MINUS_DEST_ALPHA,
    DS_DBF_DST_COLOR,
    DS_DBF_SRC_COLOR,
    DS_DBF_ONE_MINUS_SRC_COLOR,
    DS_DBF_ONE_MINUS_DEST_COLOR,
    DS_DBF_QUANTITY
}
DS_DST_BLEND_FACTOR;

// Alpha Testing Values
typedef enum tag_DS_TEST_FACTOR
{
    DS_TEST_NEVER,
    DS_TEST_LESS,
    DS_TEST_EQUAL,
    DS_TEST_LEQUAL,
    DS_TEST_GREATER,
    DS_TEST_NOTEQUAL,
    DS_TEST_GEQUAL,
    DS_TEST_ALWAYS,
    DS_TEST_QUANTITY
}
DS_TEST_FACTOR;


@interface DSAlphaState : DSGlobalState
{
    BOOL m_enabled;
    DS_SRC_BLEND_FACTOR m_srcBlend;
    DS_DST_BLEND_FACTOR m_dstBlend;
    
    BOOL m_alphaTestEnabled;
    DS_TEST_FACTOR m_alphaTestFactor;
    GLfloat m_alphaTestReference;
}

@property (nonatomic, assign) BOOL Enabled;
@property (nonatomic, assign) DS_SRC_BLEND_FACTOR SrcBlend;
@property (nonatomic, assign) DS_DST_BLEND_FACTOR DstBlend;
@property (nonatomic, assign) BOOL AlphaTestEnabled;
@property (nonatomic, assign) DS_TEST_FACTOR AlphaTestFactor;
@property (nonatomic, assign) GLfloat AlphaTestReference;

@end
