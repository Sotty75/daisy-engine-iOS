//
//  DSBtBroadphaseInterface.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "BtCollisionShape.h"
#import "btBulletCollisionCommon.h"
#import "btBulletDynamicsCommon.h"

@interface BtCollisionShape ()
{
    btCollisionShape *m_wrapped;
}
@end

@implementation BtCollisionShape

#pragma mark -
#pragma mark Wrapping Logic

- (void*) getWrappedObject
{
    return m_wrapped;
}

- (id) initStaticPlaneShapeWithNormal:(GLKVector3)normal andPlaneConstant:(GLfloat)constant
{
    if (self = [super init])
    {
        m_wrapped = new btStaticPlaneShape(btVector3(normal.x, normal.y, normal.z), constant);
    }
    
    return self;
}

- (id) initSphereShapeWithRadius:(GLfloat)radius
{
    if (self = [super init])
    {
        m_wrapped = new btSphereShape(radius);
    }
    
    return self;
}

- (void) dealloc
{
    delete m_wrapped;
    [super dealloc];
}

#pragma mark -
#pragma mark Wrapped Methods
- (void) calculateLocalInertiaFromMass:(GLfloat)mass andInertia:(GLKVector3)inertia
{
    btScalar m = mass;
    btVector3 i = btVector3(inertia.x, inertia.y, inertia.z);
    
    m_wrapped->calculateLocalInertia(m, i);
}

@end
