//
//  DSStack.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSStack.h"

@implementation DSStack

@synthesize Count = m_count;
@synthesize Array = m_array;

- (id) init
{
    if (self = [super init])
    {
        m_array = [[NSMutableArray alloc] init];
        m_count = 0;
    }
    
    return self;
}

- (void)dealloc {
    [m_array release];
    [self dealloc];
    [super dealloc];
}

- (void) push:(id)item
{
    [m_array addObject:item];
    m_count = m_array.count;
}

- (id) pop
{
    id obj = nil;
    if(m_array.count > 0)
    {
        obj = [[[m_array lastObject] retain] autorelease];
        [m_array removeLastObject];
        m_count = m_array.count;
    }
    
    return obj;
}

- (id) getTop
{
    id obj = nil;
    if(m_array.count > 0)
        obj = [[[m_array lastObject] retain] autorelease];
    
    return obj;
}

- (void)clear
{
    [m_array removeAllObjects];
    m_count = 0;
}

@end
