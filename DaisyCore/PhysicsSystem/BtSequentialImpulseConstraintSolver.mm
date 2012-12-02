//
//  DSBtBroadphaseInterface.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "BtSequentialImpulseConstraintSolver.h"
#import "btBulletCollisionCommon.h"
#import "btBulletDynamicsCommon.h"

@interface BtSequentialImpulseConstraintSolver ()
{
    btSequentialImpulseConstraintSolver *m_wrapped;
}
@end

@implementation BtSequentialImpulseConstraintSolver

#pragma mark -
#pragma mark Wrapping Logic

- (void*) getWrappedObject
{
    return m_wrapped;
}

- (id) init
{
    if (self = [super init])
    {
        m_wrapped = new btSequentialImpulseConstraintSolver;
    }
    
    return self;
}

- (void) dealloc
{
    delete m_wrapped;
    [super dealloc];
}

@end
