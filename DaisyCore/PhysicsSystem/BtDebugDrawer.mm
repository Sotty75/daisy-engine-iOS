//
//  BtDebugDrawer.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/23/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "BtDebugDrawer.h"
#import "btCustomDebugDrawer.h"

@interface BtDebugDrawer ()
{
    btCustomDebugDrawer *m_wrapped;
}
@end


@implementation BtDebugDrawer

#pragma mark -
#pragma mark Initialization / Release Methods
- (id) init
{
    if (self = [super init])
    {
        m_wrapped = new btCustomDebugDrawer();
    }
    
    return self;
}

- (void) dealloc
{
    delete m_wrapped;
    [super dealloc];
}

#pragma mark -
#pragma mark Wrapping Logic
- (void*) getWrappedObject
{
    return m_wrapped;
}

- (void) setDebugMode:(DS_DEBUG_MODE)mode
{
    switch (mode)
    {
        case DS_DEBUG_MODE_NONE:
            m_wrapped->setDebugMode(0);
            break;
        case DS_DEBUG_MODE_WIREFRAME:
            m_wrapped->setDebugMode(1);
            break;
        default:
            m_wrapped->setDebugMode(0);
            break;
    }

    return;
}
@end
