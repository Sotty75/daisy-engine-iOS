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

@property (nonatomic, strong) BtRigidBody* RigidBody;
@property (nonatomic, strong) BtCollisionShape* CollisionShape;
@property (nonatomic, strong) BtDefaultMotionState* MotionState;
@property (nonatomic, strong) BtRigidBodyConstructionInfo *ConstructionInfo;


// World Transform Setters/Getters
- (void) setRestitution:(GLfloat)restitution;
- (DSTransform*) getWorldTransform;


@end
