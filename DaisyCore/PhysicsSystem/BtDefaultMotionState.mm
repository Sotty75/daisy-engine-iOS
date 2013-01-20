//
//  DSBtBroadphaseInterface.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "BtDefaultMotionState.h"
#import "btBulletCollisionCommon.h"
#import "btBulletDynamicsCommon.h"

@interface BtDefaultMotionState ()
{
    btDefaultMotionState *m_wrapped;
}
@end

@implementation BtDefaultMotionState

#pragma mark -
#pragma mark Wrapping Logic

- (void*) getWrappedObject
{
    return m_wrapped;
}

- (id) initWithQuaternion:(GLKQuaternion)quaternion andTranslation:(GLKVector3)translation
{
    if (self = [super init])
    {
        btQuaternion q = btQuaternion(quaternion.x, quaternion.y, quaternion.z, quaternion.w);
        btVector3 t = btVector3(translation.x, translation.y, translation.z);
        
        m_wrapped = new btDefaultMotionState(btTransform(q,t));
    }
    
    return self;
}

- (id) initWithRotation:(GLKMatrix3)rotation andTranslation:(GLKVector3)translation
{
    if (self = [super init])
    {
        btMatrix3x3 r = btMatrix3x3(rotation.m00, rotation.m10, rotation.m20, rotation.m01, rotation.m11, rotation.m21, rotation.m02, rotation.m12, rotation.m22);
        btVector3 t = btVector3(translation.x, translation.y, translation.z);
        
        m_wrapped = new btDefaultMotionState(btTransform(r,t));
    }
    
    return self;
}

- (id) initWithTrasnsform:(DSTransform*)transform
{
    if (self = [super init])
    {
        GLKMatrix3 rotation = transform.Rotate;
        GLKVector3 translation = transform.Translate;
        
        btMatrix3x3 r = btMatrix3x3(rotation.m00, rotation.m10, rotation.m20, rotation.m01, rotation.m11, rotation.m21, rotation.m02, rotation.m12, rotation.m22);
        btVector3 t = btVector3(translation.x, translation.y, translation.z);
        
        m_wrapped = new btDefaultMotionState(btTransform(r,t));
    }
    
    return self;
}

- (void) dealloc
{
    delete m_wrapped;
    [super dealloc];
}

- (DSTransform *) getDaisyTransform
{

    btTransform btTransform;
    btScalar btMatrix[16];
    m_wrapped->getWorldTransform(btTransform);
    btTransform.getOpenGLMatrix(btMatrix);
    
    GLKVector3 glScale = GLKVector3Make(1, 1, 1);
    GLKVector3 glTranslation = GLKVector3Make(btMatrix[12], btMatrix[13], btMatrix[14]);
    GLKMatrix3 glRotation = GLKMatrix3Make(btMatrix[0], btMatrix[1], btMatrix[2],
                                           btMatrix[4], btMatrix[5], btMatrix[6],
                                           btMatrix[8], btMatrix[9], btMatrix[10]);

    // NSLog(@"Current Position: %f", glTranslation.y);
    return [[[DSTransform alloc] initWithRotation:glRotation
                                         withTranslation:glTranslation
                                               withScale:glScale
                                               isUniform:YES] autorelease];    
}
@end
