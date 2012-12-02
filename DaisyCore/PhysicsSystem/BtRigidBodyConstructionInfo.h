//
//  DSBtBroadphaseInterface.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "BtCollisionShape.h"
#import "BtDefaultMotionState.h"

@interface BtRigidBodyConstructionInfo : NSObject
{
}

- (void*) getWrappedObject;

- (id) initWithMass:(GLfloat)mass
    withMotionState:(BtDefaultMotionState*)mState
          withShape:(BtCollisionShape*)shape
        withInertia:(GLKVector3)localInertia;

@end
