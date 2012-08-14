//
//  DSZBufferState.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSZBufferState.h"

@implementation DSZBufferState

@synthesize Enabled = m_enabled;
@synthesize Writable = m_writable;
@synthesize Compare = m_compare;

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init]) 
    {
        self.Enabled = YES;
        self.Writable = YES;
        self.Compare = DS_ZBUFFER_LEQUAL;
    }
    
    return self;
}

#pragma mark -
#pragma mark Instance Methods
- (DSGlobalStateType) getGlobalStateType
{
    return DS_GLOBALSTATE_ZBUFFER;
}
@end
