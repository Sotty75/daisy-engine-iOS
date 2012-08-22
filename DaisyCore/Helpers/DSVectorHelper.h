//
//  DSVectorHelper.h
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSTypes.h"

@interface DSVectorHelper : NSObject
+ (GLfloat) GLKVector2LenghtSquared:(GLKVector2)vector;
+ (GLfloat) GLKVector3LenghtSquared:(GLKVector3)vector;
@end
