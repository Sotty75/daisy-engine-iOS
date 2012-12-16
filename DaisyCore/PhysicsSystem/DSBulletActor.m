//
//  DSPhysicsActor.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBulletActor.h"

@implementation DSBulletActor

@synthesize RigidBody = m_rigidBody;
@synthesize RigidBodyCI = m_rigidBodyCI;
@synthesize CollisionShape = m_collisionShape;
@synthesize MotionState = m_motionState;

- (DSTransform *) getDaisyTransform
{
    return [m_motionState getDaisyTransform];
}

@end
