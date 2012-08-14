//
//  DSFogState.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSFogState.h"

@implementation DSFogState

@synthesize Enabled = m_enabled;
@synthesize Start = m_start;
@synthesize End = m_end;
@synthesize Color = m_color;
@synthesize Density = m_density;
@synthesize DensityFunction = m_densityFunction;
@synthesize ApplyFunction = m_applyFunction;


#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init]) 
    {
        self.Enabled = NO;
        self.Start = 0;
        self.End = 1;
        self.Density = 1;
        self.Color = GLKVector4Make(0, 0, 0, 1);
        self.DensityFunction = DS_DF_LINEAR;
        self.ApplyFunction = DS_AF_PER_VERTEX;
    }
    
    return self;
}

#pragma mark -
#pragma mark Instance Methods
- (DSGlobalStateType) getGlobalStateType
{
    return DS_GLOBALSTATE_FOG;
}


@end
