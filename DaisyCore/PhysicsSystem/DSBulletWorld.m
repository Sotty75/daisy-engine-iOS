//
//  DSPhysicsWorld.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBulletWorld.h"

@implementation DSBulletWorld

@synthesize SimulationPace = m_simulationPace;
@synthesize SimulationSubStep = m_simulationSubStep;

- (id) init
{
    if (self = [super init])
    {
        m_broadphase = [[BtBroadphaseInterface alloc] init];
        m_collisionConfig = [[BtDefaultCollisionConfiguration alloc] init];
        m_dispatcher = [[BtCollisionDispatcher alloc] initWithCollisionConfiguration:m_collisionConfig];
        m_solver = [[BtSequentialImpulseConstraintSolver alloc] init];
        m_world = [[BtDiscreteDynamicsWorld alloc] initWithDispatcher:m_dispatcher
                                                       withBroadphase:m_broadphase
                                                            withSover:m_solver
                                           withCollisionConfiguration:m_collisionConfig];
        
        
        [m_world setGravity:GLKVector3Make(0, 0, -10)];
        
        m_actorsList = [[NSMutableArray alloc] initWithCapacity:0];
        m_actorsCount = 0;
    }
    
    return self;
}

- (void) addActor:(DSBulletActor*)actor
{
    if (actor != nil)
    {
        // Add a reference to this actor to the
        // internal list of actors
        [m_actorsList addObject:actor];

        // Add the rigid body bullet entity to the bullet physics world
        [m_world addRigidBody:actor.RigidBody];
        
        // Increment actors counter
        m_actorsCount++;
    }
    
    return;
}

- (void) removeActor:(DSBulletActor*)actor
{
    if (actor != nil)
    {
        int initialSize = [m_actorsList count];
        
        // Remove all references to this actor from the
        // internal list of actors
        for (DSBulletActor *currentActor in m_actorsList)
        {
            if ([currentActor isEqual:actor])
            {
                [m_actorsList removeObject:actor];
            }
        }

        // Add the rigid body bullet entity to the bullet physics world
        [m_world removeRigidBody:actor.RigidBody];

        // decrement actors counter
        m_actorsCount = m_actorsCount - (initialSize - [m_actorsList count]);

    }

    return;
}

- (void) setWorldGravity:(GLKVector3)gravity
{
    [m_world setGravity:gravity];
    
    return;
}

- (void) updateSimulation
{
    // To be decided about how to increase simulation (frame vs. settings timestamp, elapsed time...)
    [m_world stepSimulationWithPace:(1/60.f) maxSubStep:10];
}

- (void) enableDebugDraw
{
    [m_world enableDebugDraw];
}

- (void) debugDraw
{
    [m_world debugDraw];
}

- (void) dealloc
{
    [m_actorsList release];
    [m_world release];
    [m_solver release];
    [m_dispatcher release];
    [m_collisionConfig release];
    [m_broadphase release];
    
    [super dealloc];
}


@end
