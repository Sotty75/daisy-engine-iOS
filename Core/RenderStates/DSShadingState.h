//
//  DSShading.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalState.h"

typedef enum tag_DS_SHADE_MODE
{
    DS_SM_FLAT,
    DS_SM_SMOOTH,
    DS_SM_QUANTITY
}
DS_SHADE_MODE;

@interface DSShadingState : DSGlobalState
{
    DS_SHADE_MODE m_shade;
}

@property (nonatomic, assign) DS_SHADE_MODE Shade;

@end
