//
//  DSPhysicsActor.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSBulletWrappers.h"
#import "DSTransform.h"

@interface DSBulletActor : NSObject
{
    BtRigidBody *m_rigidBody;
    BtCollisionShape *m_collisionShape;
    BtDefaultMotionState *m_motionState;
    BtRigidBodyConstructionInfo *m_constructionInfo;
}

@property (nonatomic, retain) BtRigidBody* RigidBody;
@property (nonatomic, retain) BtCollisionShape* CollisionShape;
@property (nonatomic, retain) BtDefaultMotionState* MotionState;
@property (nonatomic, retain) BtRigidBodyConstructionInfo *ConstructionInfo;


// World Transform Setters/Getters
- (void) setRestitution:(GLfloat)restitution;
- (DSTransform*) getWorldTransform;


@end
