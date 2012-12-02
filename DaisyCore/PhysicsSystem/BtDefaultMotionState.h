//
//  DSBtBroadphaseInterface.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSTransformation.h"

@interface BtDefaultMotionState : NSObject
{}

- (void*) getWrappedObject;

- (id) initWithQuaternion:(GLKQuaternion)quaternion andTranslation:(GLKVector3)translation;
- (id) initWithRotation:(GLKMatrix3)rotation andTranslation:(GLKVector3)translation;
- (id) initWithTrasnsformation:(DSTransformation*)transformation;

@end
