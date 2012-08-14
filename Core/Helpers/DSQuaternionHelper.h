//
//  DSQuaternionHelper.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 2/14/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSTypes.h"


@interface DSQuaternionHelper : NSObject
{}

+ (GLKQuaternion) CreateFromVector:(GLKVector3)startVector toVector:(GLKVector3)endVector;
+ (GLKQuaternion) Rotated:(GLKQuaternion)a by:(GLKQuaternion)b;
@end


