//
//  DSInputController.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <GLKit/GLKit.h>
#import "DSController.h"
#import "DSVectorHelper.h"
#import "DSQuaternionHelper.h"
#import "DSGlobalSettings.h"

@interface DSInputController : DSController
{}

- (void) onFingerUp:(GLKVector2)location;
- (void) onFingerDown:(GLKVector2)location;
- (void) onFingerMoveFrom:(GLKVector2)oldLocation to:(GLKVector2)newLocation;
- (void) onRotate:(DSDeviceOrientation) newOrientation;

@end
