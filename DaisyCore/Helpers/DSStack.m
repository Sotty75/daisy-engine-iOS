//
//  DSStack.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSStack.h"

@implementation DSStack

@synthesize Data = m_array;

- (id) init
{
    if (self = [super init])
    {
        m_array = [[NSMutableArray alloc] init];
    }
    
    return self;
}

- (void) push:(id)item
{
    if (item != nil)
    {
        [m_array addObject:item];
    }
    
    return;
}

- (id) pop
{
    id obj = nil;
    if([m_array count] > 0)
    {
        obj = [[[m_array lastObject] retain] autorelease];
        [m_array removeLastObject];
    }
    
    return obj;
}

- (id) getTop
{
    id obj = nil;
    if([m_array count] > 0)
        obj = [[[m_array lastObject] retain] autorelease];
    
    return obj;
}


- (NSUInteger) count
{
    return [m_array count];
}

- (void)clear
{
    [m_array removeAllObjects];
}

- (void) dealloc
{
    [m_array release];
    [super dealloc];
}

@end
