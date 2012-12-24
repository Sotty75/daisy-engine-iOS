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

#pragma mark -
#pragma mark Initialization / Release Methods
- (id) initWithConstructionInfo:(BtRigidBodyConstructionInfo*)ci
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

#pragma mark -
#pragma mark Setters / Getters Methods
- (void) setRestitution:(GLfloat)restitution
{
    m_wrapped->setRestitution(restitution);
}

@end
