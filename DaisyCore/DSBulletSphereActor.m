//
//  DSBulletSphereActor.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBulletSphereActor.h"

@implementation DSBulletSphereActor

- (id) initWithRadius:(GLfloat)radius withTransform:(DSTransform*)transform
             withMass:(GLfloat)mass withInertia:(GLKVector3)inertia
{
    if (self = [super init])
    {
        m_collisionShape = [[BtCollisionShape alloc] initSphereShapeWithRadius:radius];
        m_motionState = [[BtDefaultMotionState alloc] initWithTrasnsform:transform];
        [m_collisionShape calculateLocalInertiaFromMass:mass andInertia:inertia];
        m_rigidBodyCI = [[BtRigidBodyConstructionInfo alloc] initWithMass:mass
                                                          withMotionState:m_motionState
                                                                withShape:m_collisionShape
                                                              withInertia:inertia];
        
        m_rigidBody = [[BtRigidBody alloc] initWithRigidBodyCI:m_rigidBodyCI];
    }
    
    return self;
}

- (id) initWithRadius:(GLfloat)radius
       withQuaternion:(GLKQuaternion)quaternion withTranslation:(GLKVector3)translation
             withMass:(GLfloat)mass withInertia:(GLKVector3)inertia
{
    if (self = [super init])
    {
        m_collisionShape = [[BtCollisionShape alloc] initSphereShapeWithRadius:radius];
        m_motionState = [[BtDefaultMotionState alloc] initWithQuaternion:quaternion andTranslation:translation];
        [m_collisionShape calculateLocalInertiaFromMass:mass andInertia:inertia];
        m_rigidBodyCI = [[BtRigidBodyConstructionInfo alloc] initWithMass:mass
                                                          withMotionState:m_motionState
                                                                withShape:m_collisionShape
                                                              withInertia:inertia];
        
        m_rigidBody = [[BtRigidBody alloc] initWithRigidBodyCI:m_rigidBodyCI];
    }
    
    return self;
}

- (id) initWithRadius:(GLfloat)radius
         withRotation:(GLKMatrix3)rotation withTranslation:(GLKVector3)translation
             withMass:(GLfloat)mass withInertia:(GLKVector3)inertia
{
    if (self = [super init])
    {
        m_collisionShape = [[BtCollisionShape alloc] initSphereShapeWithRadius:radius];
        m_motionState = [[BtDefaultMotionState alloc] initWithRotation:rotation andTranslation:translation];
        [m_collisionShape calculateLocalInertiaFromMass:mass andInertia:inertia];
        m_rigidBodyCI = [[BtRigidBodyConstructionInfo alloc] initWithMass:mass
                                                          withMotionState:m_motionState
                                                                withShape:m_collisionShape
                                                              withInertia:inertia];
        
        m_rigidBody = [[BtRigidBody alloc] initWithRigidBodyCI:m_rigidBodyCI];
    }
    
    return self;
}


@end
