//
//  DSAnimation.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 3/11/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSAnimation.h"

@implementation DSAnimation

- (id) init
{
    if (self = [super init])
    {
        m_startingVisuals = [[NSMutableArray alloc] initWithCapacity:6];
        m_endingVisuals = [[NSMutableArray alloc] initWithCapacity:6];
        
        for (int i = 0; i < 6; ++i)
        {
            DSVisual *startVisual = [[DSVisual alloc] init];
            DSVisual *endVisual = [[DSVisual alloc] init];
            [m_startingVisuals insertObject:startVisual atIndex:i];    
            [m_endingVisuals insertObject:endVisual atIndex:i];    
            [startVisual release];
            [endVisual release];
        }
        
    }
    
    return self;
}

- (void) dealloc
{
    [m_startingVisuals release];
    [m_endingVisuals release];
    
    [super dealloc];
}

@end
