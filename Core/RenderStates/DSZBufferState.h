//
//  DSZBufferState.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalState.h"

typedef enum tag_DS_ZBUFFER_COMPARE
{
    DS_ZBUFFER_NEVER,
    DS_ZBUFFER_ALWAYS,
    DS_ZBUFFER_LESS,
    DS_ZBUFFER_LEQUAL,
    DS_ZBUFFER_EQUAL,
    DS_ZBUFFER_GREATER,
    DS_ZBUFFER_GEQUAL,
    DS_ZBUFFER_NOTEQUAL
}
DS_ZBUFFER_COMPARE;

@interface DSZBufferState : DSGlobalState
{
    BOOL m_enabled;
    BOOL m_writable;
    DS_ZBUFFER_COMPARE m_compare;
}

@property (nonatomic, assign) BOOL Enabled;
@property (nonatomic, assign) BOOL Writable;
@property (nonatomic, assign) DS_ZBUFFER_COMPARE Compare;
@end
