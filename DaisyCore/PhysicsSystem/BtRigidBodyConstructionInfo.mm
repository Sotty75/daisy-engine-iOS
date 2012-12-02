//
//  DSBtBroadphaseInterface.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "BtRigidBodyConstructionInfo.h"
#import "btBulletCollisionCommon.h"
#import "btBulletDynamicsCommon.h"

@interface BtRigidBodyConstructionInfo ()
{
    btRigidBody::btRigidBodyConstructionInfo *m_wrapped;
}
@end

@implementation BtRigidBodyConstructionInfo

#pragma mark -
#pragma mark Wrapping Logic

- (void*) getWrappedObject
{
    return m_wrapped;
}

- (id) initWithMass:(GLfloat)mass
    withMotionState:(BtDefaultMotionState*)mState
          withShape:(BtCollisionShape*)shape
        withInertia:(GLKVector3)localInertia
{
    
    if (self = [super init])
    {
        m_wrapped = (btRigidBody::btRigidBodyConstructionInfo *)malloc(sizeof(btRigidBody::btRigidBodyConstructionInfo));
        btRigidBody::btRigidBodyConstructionInfo ci(mass, (btDefaultMotionState*)[mState getWrappedObject],
                                                    (btCollisionShape*)[shape getWrappedObject],
                                                    btVector3(localInertia.x, localInertia.y, localInertia.z));
        
        memcpy(m_wrapped, &ci, sizeof(btRigidBody::btRigidBodyConstructionInfo));
    }
    
    return self;
}

- (void) dealloc
{
    free(m_wrapped);
    [super dealloc];
}

@end
