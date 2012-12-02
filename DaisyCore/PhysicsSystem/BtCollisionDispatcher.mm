//
//  DSBtBroadphaseInterface.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "BtCollisionDispatcher.h"
#import "btBulletCollisionCommon.h"
#import "btBulletDynamicsCommon.h"

@interface BtCollisionDispatcher ()
{
    btCollisionDispatcher *m_wrapped;
}
@end

@implementation BtCollisionDispatcher

#pragma mark -
#pragma mark Wrapping Logic

- (void*) getWrappedObject
{
    return m_wrapped;
}

- (id) initWithCollisionConfiguration:(BtDefaultCollisionConfiguration*)configuration
{
    if (self = [super init])
    {
        m_wrapped = new btCollisionDispatcher((btCollisionConfiguration*)[configuration getWrappedObject]);
    }
    
    return self;
}

- (void) dealloc
{
    delete m_wrapped;
    
    [super dealloc];
}

@end
