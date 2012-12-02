//
//  DSBtBroadphaseInterface.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "BtRigidBody.h"
#import "btBulletCollisionCommon.h"
#import "btBulletDynamicsCommon.h"

@interface BtRigidBody ()
{
    btRigidBody *m_wrapped;
}
@end

@implementation BtRigidBody

#pragma mark -
#pragma mark Wrapping Logic

- (void*) getWrappedObject
{
    return m_wrapped;
}

- (id) initWothRigidBodyCI:(BtRigidBodyConstructionInfo*)ci
{
    if (self = [super init])
    {
        m_wrapped = new btRigidBody(*((btRigidBody::btRigidBodyConstructionInfo *)[ci getWrappedObject]));
    }
    
    return self;
}

- (void) dealloc
{
    delete m_wrapped;
    [super dealloc];
}

- (DSTransformation*) getWorldTransform
{
    btTransform trans;
    btMotionState*	motionState = m_wrapped->getMotionState();
    if (motionState != NULL)
    {
        motionState->getWorldTransform(trans);

        // convert rotation
        btQuaternion quat = trans.getRotation();
        GLKQuaternion glQuat = GLKQuaternionMake(quat.x(), quat.y(), quat.z(), quat.w());
        GLKMatrix3 glRotation = GLKMatrix3MakeWithQuaternion(glQuat);
        
        // convert translation
        btVector3 origin = trans.getOrigin();
        GLKVector3 glTranslation = GLKVector3Make(origin.x(), origin.y(), origin.z());
        
        m_worldTransform = [[DSTransformation alloc] initWithRotation:glRotation withTranslation:glTranslation withScale:GLKVector3Make(1,1,1) isUniform:YES];
    }
    
    return m_worldTransform;
}
@end
