//
//  DSBtBroadphaseInterface.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "BtCollisionShape.h"
#import "BtDefaultMotionState.h"
#import "DSTransform.h"

@interface BtRigidBodyConstructionInfo : NSObject
{
    GLfloat m_mass;
    GLfloat m_friction;
    GLfloat m_linearDamping;
    GLfloat m_linearSleepingThreshold;
    GLfloat m_restitution;
    GLKVector3 m_localInertia;
    BtDefaultMotionState *m_motionState;
    BtCollisionShape *m_collisionShape;
}

@property (nonatomic, retain) BtDefaultMotionState *MotionState;
@property (nonatomic, retain) BtCollisionShape *CollisionShape;

// Bullet Wrapping Mehtods
- (void*) getWrappedObject;

// Initialization / Release Methods
- (id) initWithShape:(BtCollisionShape*)shape andMotionState:(BtDefaultMotionState*)motionState;

// Physical properties setters / getters
- (void) setMass:(GLfloat)mass;
- (void) setFriction:(GLfloat)friction;
- (void) setLinearDamping:(GLfloat)linearDamping;
- (void) setLinearSleepingThreshold:(GLfloat)LinearSleepingThreshold;
- (void) setRestitution:(GLfloat)restitution;
- (void) setLocalInertia:(GLKVector3)inertia;
- (void) createConstructionInfo;
@end
