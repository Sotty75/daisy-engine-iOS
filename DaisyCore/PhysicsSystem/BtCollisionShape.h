//
//  DSBtBroadphaseInterface.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>

@interface BtCollisionShape : NSObject
{}

- (void*) getWrappedObject;

- (id) initStaticPlaneShapeWithNormal:(GLKVector3)normal andPlaneConstant:(GLfloat)constant;
- (id) initSphereShapeWithRadius:(GLfloat)radius;

- (void) calculateLocalInertiaFromMass:(GLfloat)mass andInertia:(GLKVector3)inertia;

@end
