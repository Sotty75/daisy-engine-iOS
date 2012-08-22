//
//  DSAlphaState.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSAlphaState.h"

@implementation DSAlphaState

@synthesize Enabled = m_enabled;
@synthesize SrcBlend = m_srcBlend;
@synthesize DstBlend = m_dstBlend;
@synthesize AlphaTestEnabled = m_alphaTestEnabled;
@synthesize AlphaTestFactor = m_alphaTestFactor;
@synthesize AlphaTestReference = m_alphaTestReference;

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init]) 
    {
        self.Enabled = NO;
        self.SrcBlend = DS_SBF_SRC_ALPHA;
        self.DstBlend = DS_DBF_ONE_MINUS_SRC_ALPHA;
        
        self.AlphaTestEnabled = NO;
        self.AlphaTestFactor = DS_TEST_ALWAYS;
        self.AlphaTestReference = 0.0f;
    }
    
    return self;
}

#pragma mark -
#pragma mark Instance Methods
- (DSGlobalStateType) getGlobalStateType
{
    return DS_GLOBALSTATE_ALPHA;
}


@end
