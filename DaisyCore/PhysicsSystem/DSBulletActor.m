//
//  DSPhysicsActor.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBulletActor.h"
// #import "btBulletCollisionCommon.h"
// #import "btBulletDynamicsCommon.h"

@implementation DSBulletActor

@synthesize RigidBody = m_rigidBody;
@synthesize CollisionShape = m_collisionShape;
@synthesize MotionState = m_motionState;
@synthesize ConstructionInfo = m_constructionInfo;

#pragma mark -
#pragma mark Initialization / Release Methods
- (void) dealloc
{
    [m_rigidBody release];
    [m_collisionShape release];
    [m_motionState release];
    [m_constructionInfo release];
    
    [super dealloc];
}

#pragma mark -
#pragma mark Getters / Setters
- (void) setRestitution:(GLfloat)restitution
{
    [m_rigidBody setRestitution:restitution];
    return;
}

- (DSTransform *) getWorldTransform
{
    return [m_motionState getDaisyTransform];
}

/*
#pragma mark -
#pragma mark World Transform Setters/Getters
- (void) setWorldTransform:(DSTransform*)transform
{
    btTransform trans;
    DSTransform *uniformScaleTransform = [[DSTransform alloc] initWithTransformation:transform];
    [uniformScaleTransform setScaleTransform:GLKVector3Make(1, 1, 1)];
    trans.setFromOpenGLMatrix(uniformScaleTransform.getHomogeneousMatrix.m);
    ((btRigidBody*)[m_rigidBody getWrappedObject])->setWorldTransform(trans);
    
    return;
}

- (DSTransform*) getWorldTransform
{
    DSTransform *worldTransform;
    btTransform bulletTransform;
    
    btMotionState*	motionState = (btMotionState*)[m_motionState getWrappedObject];
    if (motionState != NULL)
    {
        motionState->getWorldTransform(trans);
        
        // convert rotation
        btQuaternion quat = trans();
        GLKQuaternion glQuat = GLKQuaternionMake(quat.x(), quat.y(), quat.z(), quat.w());
        GLKMatrix3 glRotation = GLKMatrix3MakeWithQuaternion(glQuat);
        
        // convert translation
        btVector3 origin = trans.getOrigin();
        GLKVector3 glTranslation = GLKVector3Make(origin.x(), origin.y(), origin.z());
        initWithQuaternion
        worldTransform = [[DSTransform alloc] initWithRotation:glRotation withTranslation:glTranslation withScale:GLKVector3Make(1,1,1) isUniform:YES];
    }
    
    return worldTransform;
}
*/

@end
