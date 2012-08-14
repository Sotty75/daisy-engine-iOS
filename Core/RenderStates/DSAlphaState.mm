//
//  DSAlphaState.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSAlphaState.h"

@implementation DSAlphaState

@synthesize BlendEnabled = m_blendEnabled;
@synthesize SrcBlend = m_srcBlend;
@synthesize DstBlend = m_dstBlend;
@synthesize TestEnabled = m_testEnabled;
@synthesize TestFactor = m_testFactor;
@synthesize TestReference = m_testReference;

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init]) 
    {
        self.BlendEnabled = NO;
        self.SrcBlend = DS_SBF_SRC_ALPHA;
        self.DstBlend = DS_DBF_ONE_MINUS_SRC_ALPHA;
        
        self.TestEnabled = NO;
        self.TestFactor = DS_TEST_ALWAYS;
        self.TestReference = 0.0f;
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
