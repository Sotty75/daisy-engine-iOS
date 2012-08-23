//
//  DSCullState.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSCullState.h"

@implementation DSCullState

@synthesize Enabled = m_enabled;
@synthesize FrontFace = m_frontFace;
@synthesize CullFace = m_cullFace;

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init]) 
    {
        self.Enabled = YES;
        self.FrontFace = DS_FT_CCW;
        self.CullFace = DS_CT_BACK;
    }
    
    return self;
}

#pragma mark -
#pragma mark Instance Methods
- (DSGlobalStateType) getGlobalStateType
{
    return DS_GLOBALSTATE_CULL;
}


@end
