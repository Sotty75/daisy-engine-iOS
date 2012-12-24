//
//  DSBtBroadphaseInterface.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "BtCollisionDispatcher.h"
#import "BtBroadphaseInterface.h"
#import "BtSequentialImpulseConstraintSolver.h"
#import "BtDefaultCollisionConfiguration.h"
#import "BtRigidBody.h"
#import "BtDebugDrawer.h"

@interface BtDiscreteDynamicsWorld : NSObject
{
    BOOL m_isDebugModeEnabled;
    BtDebugDrawer *m_debugDrawer;
}

- (void*) getWrappedObject;
- (id) initWithDispatcher:(BtCollisionDispatcher*)dispatcher
           withBroadphase:(BtBroadphaseInterface*)broadphase
                withSover:(BtSequentialImpulseConstraintSolver*)solver
withCollisionConfiguration:(BtDefaultCollisionConfiguration*)configuration;

- (void) setGravity:(GLKVector3)gravity;
- (void) addRigidBody:(BtRigidBody*)rigidBody;
- (void) removeRigidBody:(BtRigidBody*)rigidBody;
- (void) stepSimulationWithPace:(GLfloat)timeStep;
- (void) stepSimulationWithPace:(GLfloat)timeStep maxSubStep:(GLint)mss;
- (void) enableDebugDraw;
- (void) debugDraw;

@end
