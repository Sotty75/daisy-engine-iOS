//
//  DSBulletPlaneActor.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBulletStaticPlaneActor.h"

@implementation DSBulletStaticPlaneActor

- (id) initWithNormal:(GLKVector3)normal withConstant:(GLfloat)constant
        withTransform:(DSTransform*)transform withInertia:(GLKVector3)inertia
{
    if (self = [super init])
    {
        m_collisionShape = [[BtCollisionShape alloc] initStaticPlaneShapeWithNormal:normal andPlaneConstant:constant];
        m_motionState = [[BtDefaultMotionState alloc] initWithTrasnsform:transform];
        m_rigidBodyCI = [[BtRigidBodyConstructionInfo alloc] initWithMass:0
                                                          withMotionState:m_motionState
                                                                withShape:m_collisionShape
                                                              withInertia:inertia];
        
        m_rigidBody = [[BtRigidBody alloc] initWithRigidBodyCI:m_rigidBodyCI];
    }
    
    return self;
}

- (id) initWithNormal:(GLKVector3)normal withConstant:(GLfloat)constant
       withQuaternion:(GLKQuaternion)quaternion withTranslation:(GLKVector3)translation
          withInertia:(GLKVector3)inertia
{
    if (self = [super init])
    {
        m_collisionShape = [[BtCollisionShape alloc] initStaticPlaneShapeWithNormal:normal andPlaneConstant:constant];
        m_motionState = [[BtDefaultMotionState alloc] initWithQuaternion:quaternion andTranslation:translation];
        m_rigidBodyCI = [[BtRigidBodyConstructionInfo alloc] initWithMass:0
                                                          withMotionState:m_motionState
                                                                withShape:m_collisionShape
                                                              withInertia:inertia];
        
        m_rigidBody = [[BtRigidBody alloc] initWithRigidBodyCI:m_rigidBodyCI];
    }
    
    return self;
}

- (id) initWithNormal:(GLKVector3)normal withConstant:(GLfloat)constant
         withRotation:(GLKMatrix3)rotation withTranslation:(GLKVector3)translation
          withInertia:(GLKVector3)inertia
{
    if (self = [super init])
    {
        m_collisionShape = [[BtCollisionShape alloc] initStaticPlaneShapeWithNormal:normal andPlaneConstant:constant];
        m_motionState = [[BtDefaultMotionState alloc] initWithRotation:rotation andTranslation:translation];
        m_rigidBodyCI = [[BtRigidBodyConstructionInfo alloc] initWithMass:0
                                                          withMotionState:m_motionState
                                                                withShape:m_collisionShape
                                                              withInertia:inertia];
        
        m_rigidBody = [[BtRigidBody alloc] initWithRigidBodyCI:m_rigidBodyCI];
    }
    
    return self;
}


- (void) dealloc
{
    [m_rigidBody release];
    [m_rigidBodyCI release];
    [m_motionState release];
    [m_collisionShape release];
    
    [super dealloc];
}

@end
