//
//  DSPhysicsWorld.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSPhysicsWorld.h"

// Bullet Physics Interface
#include "btBulletCollisionCommon.h"
#include "btBulletDynamicsCommon.h"

@interface DSPhysicsWorld ()
{
    btBroadphaseInterface* m_broadphase;
    btDefaultCollisionConfiguration* m_collisionConfiguration;
    btCollisionDispatcher* m_collisionDispatcher;
    btSequentialImpulseConstraintSolver* m_solver;
    btDiscreteDynamicsWorld *m_discreteWorld;
    
    NSMutableArray *m_actorsList;
    btVector3 m_gravity;
}
@end

@implementation DSPhysicsWorld

- (id) init
{
    if (self = [super init])
    {
        m_broadphase = new btDbvtBroadphase();
        m_collisionConfiguration = new btDefaultCollisionConfiguration();
        m_collisionDispatcher = new btCollisionDispatcher(m_collisionConfiguration);
        m_solver = new btSequentialImpulseConstraintSolver;

        m_discreteWorld = new btDiscreteDynamicsWorld(m_collisionDispatcher,
                                                      m_broadphase, m_solver,
                                                      m_collisionConfiguration);
        
    }
    
    return self;
}

- (void) addActor:(DSPhysicsActor*)actor
{
    return;
}

- (void) removeActor:(DSPhysicsActor*)actor
{
    return;
}

- (void) setWorldGravity:(GLKVector3)gravity
{
    m_gravity = btVector3(gravity.x, gravity.y, gravity.z);
    m_discreteWorld->setGravity(m_gravity);
    
    return;
}

- (void) dealloc
{
    for (DSPhysicsActor *currentActor in m_actorsList)
    {
        // m_discreteWorld->removeRigidBody(currentActor->m_rigidBody);
        [currentActor release];
    }

    delete m_discreteWorld;
    delete m_solver;
    delete m_collisionConfiguration;
    delete m_collisionDispatcher;
    delete m_broadphase;
    
    [super dealloc];
}


@end
