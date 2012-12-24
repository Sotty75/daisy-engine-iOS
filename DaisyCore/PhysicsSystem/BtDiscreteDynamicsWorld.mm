//
//  DSBtBroadphaseInterface.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "BtDiscreteDynamicsWorld.h"
#import "btBulletCollisionCommon.h"
#import "btBulletDynamicsCommon.h"
#import "BtCustomDebugDrawer.h"

@interface BtDiscreteDynamicsWorld ()
{
    btDiscreteDynamicsWorld *m_wrapped;
}
@end

@implementation BtDiscreteDynamicsWorld

#pragma mark -
#pragma mark Wrapping Logic
- (void*) getWrappedObject
{
    return m_wrapped;
}

- (id) initWithDispatcher:(BtCollisionDispatcher*)dispatcher
           withBroadphase:(BtBroadphaseInterface*)broadphase
                withSover:(BtSequentialImpulseConstraintSolver*)solver
withCollisionConfiguration:(BtDefaultCollisionConfiguration*)configuration
{
    if (self = [super init])
    {
        m_isDebugModeEnabled = NO;
        m_wrapped = new btDiscreteDynamicsWorld((btDispatcher*)[dispatcher getWrappedObject],
                                                (btBroadphaseInterface*)[broadphase getWrappedObject],
                                                (btSequentialImpulseConstraintSolver*)[solver getWrappedObject],
                                                (btDefaultCollisionConfiguration*)[configuration getWrappedObject]);
        
        
    }
    
    return self;
}

- (void) dealloc
{
    delete m_wrapped;

    [m_debugDrawer release];
    [super dealloc];
}

#pragma mark -
#pragma mark Wrapped Methods
- (void) setGravity:(GLKVector3)gravity
{
    m_wrapped->setGravity(btVector3(gravity.x, gravity.y, gravity.z));
}

- (void) addRigidBody:(BtRigidBody*)rigidBody
{
    m_wrapped->addRigidBody((btRigidBody *)[rigidBody getWrappedObject]);
}

- (void) removeRigidBody:(BtRigidBody*)rigidBody
{
    m_wrapped->removeRigidBody((btRigidBody *)[rigidBody getWrappedObject]);
}

- (void) stepSimulationWithPace:(GLfloat)timeStep
{
    m_wrapped->stepSimulation(timeStep);
}

- (void) stepSimulationWithPace:(GLfloat)timeStep maxSubStep:(GLint)mss
{
    m_wrapped->stepSimulation(timeStep, mss);
}

- (void) enableDebugDraw
{
    m_isDebugModeEnabled = YES;
    
    m_debugDrawer = [[BtDebugDrawer alloc] init];
    [m_debugDrawer setDebugMode:DS_DEBUG_MODE_WIREFRAME];
    m_wrapped->setDebugDrawer((btIDebugDraw*)[m_debugDrawer getWrappedObject]);
    
    return;
}

- (void) debugDraw
{
    if (m_isDebugModeEnabled)
        m_wrapped->debugDrawWorld();
    
    return;
}
@end
