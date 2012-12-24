//
//  DSPhysicsWorld.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSBulletWrappers.h"
#import "DSBulletActor.h"

@interface DSBulletWorld : NSObject
{
    BtBroadphaseInterface *m_broadphase;
    BtCollisionDispatcher *m_dispatcher;
    BtDefaultCollisionConfiguration *m_collisionConfig;
    BtDiscreteDynamicsWorld *m_world;
    BtSequentialImpulseConstraintSolver *m_solver;
    
    // Actors Management
    NSMutableArray *m_actorsList;
    int m_actorsCount;
    
    // Simulation Settings
    GLfloat m_simulationPace;
    GLfloat m_simulationSubStep;
}

@property (nonatomic, readwrite) GLfloat SimulationPace;
@property (nonatomic, readwrite) GLfloat SimulationSubStep;

- (id) init;
- (void) addActor:(DSBulletActor*)actor;
- (void) removeActor:(DSBulletActor*)actor;
- (void) setWorldGravity:(GLKVector3)gravity;
- (void) updateSimulation;
- (void) enableDebugDraw;
- (void) debugDraw;

@end
