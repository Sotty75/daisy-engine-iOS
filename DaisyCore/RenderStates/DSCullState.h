//
//  DSCullState.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalState.h"

typedef enum tag_DS_FRONT_TYPE
{
    DS_FT_CCW,
    DS_FT_CW,
    DS_FT_QUANTITY
}
DS_FRONT_TYPE;

typedef enum tag_DS_CULL_TYPE
{
    DS_CT_FRONT,
    DS_CT_BACK,
    DS_CT_FRONT_AND_BACK,
    DS_CT_QUANTITY
}
DS_CULL_TYPE;

@interface DSCullState : DSGlobalState
{
    BOOL m_enabled;
    DS_FRONT_TYPE m_frontFace;
    DS_CULL_TYPE m_cullFace;
}

@property (nonatomic, assign) BOOL Enabled;
@property (nonatomic, assign) DS_FRONT_TYPE FrontFace;
@property (nonatomic, assign) DS_CULL_TYPE CullFace;

@end
