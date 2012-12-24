//
//  DSBtBroadphaseInterface.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "BtRigidBodyConstructionInfo.h"
#import "DSTransform.h"

@interface BtRigidBody : NSObject
{
}

// Wrapping Entities
- (void*) getWrappedObject;

// Initialization Methods
- (id) initWithConstructionInfo:(BtRigidBodyConstructionInfo*)ci;

// Getters / Setters
- (void) setRestitution:(GLfloat)restitution;

@end
