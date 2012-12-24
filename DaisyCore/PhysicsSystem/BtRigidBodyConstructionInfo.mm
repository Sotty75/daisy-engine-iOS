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

@synthesize MotionState = m_motionState;
@synthesize CollisionShape = m_collisionShape;

#pragma mark -
#pragma mark Wrapping Logic
- (void*) getWrappedObject
{
    return m_wrapped;
}

#pragma mark -
#pragma mark Initialization/Release Methods

- (id) initWithShape:(BtCollisionShape*)shape andMotionState:(BtDefaultMotionState*)motionState
{
    if (self = [super init])
    {
        m_motionState = motionState;
        m_collisionShape = shape;
    }
    
    return self;
}

- (void) dealloc
{
    if (m_wrapped != NULL)
    {
        free(m_wrapped);
    }
    
    [self.MotionState release];
    [self.CollisionShape release];
    
    [super dealloc];
}

#pragma mark -
#pragma mark Physical properties setters / getters
- (void) setMass:(GLfloat)mass
{
    m_mass = mass;
    return;
}

- (void) setFriction:(GLfloat)friction
{
    m_friction = friction;
    return;
}

- (void) setLinearDamping:(GLfloat)linearDamping
{
    m_linearDamping = linearDamping;
    return;
}

- (void) setLinearSleepingThreshold:(GLfloat)linearSleepingThreshold
{
    m_linearSleepingThreshold = linearSleepingThreshold;
    return;
}

- (void) setRestitution:(GLfloat)restitution
{
    m_restitution = restitution;
    return;
}

- (void) setLocalInertia:(GLKVector3)inertia
{
    m_localInertia = GLKVector3Make(inertia.x, inertia.y, inertia.z);
    return;
}

- (void) createConstructionInfo
{
    m_wrapped = (btRigidBody::btRigidBodyConstructionInfo *)malloc(sizeof(btRigidBody::btRigidBodyConstructionInfo));
    btRigidBody::btRigidBodyConstructionInfo ci(m_mass, (btDefaultMotionState*)[m_motionState getWrappedObject],
                                                (btCollisionShape*)[m_collisionShape getWrappedObject],
                                                btVector3(m_localInertia.x, m_localInertia.y, m_localInertia.z));
    
    ci.m_restitution = m_restitution;
    
    memcpy(m_wrapped, &ci, sizeof(btRigidBody::btRigidBodyConstructionInfo));
}

@end
