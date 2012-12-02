//
//  DSPhysicsWorld.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSPhysicsActor.h"

@interface DSPhysicsWorld : NSObject
{
}

- (id) init;
- (void) addActor:(DSPhysicsActor*)actor;
- (void) removeActor:(DSPhysicsActor*)actor;
- (void) setWorldGravity:(GLKVector3)gravity;
@end
