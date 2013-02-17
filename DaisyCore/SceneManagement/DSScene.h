//
//  DSScene.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSObject.h"
#import "DSSpatial.h"
#import "DSBulletPhysics.h"

@interface DSScene : DSObject
{
    DSBulletWorld *m_physicsWorld;
}

@property (nonatomic, strong) DSBulletWorld * PhysicsWorld;

- (void) updateWorld;
- (void) render;
- (DSSpatial *) getRootNode;

@end
