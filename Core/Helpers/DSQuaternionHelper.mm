//
//  DSQuaternionHelper.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 2/14/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSQuaternionHelper.h"

@implementation DSQuaternionHelper


+ (GLKQuaternion) CreateFromVector:(GLKVector3)startVector toVector:(GLKVector3)endVector
{
    GLKVector3 temp = GLKVector3MultiplyScalar(endVector, -1);
    if (GLKVector3AllEqualToVector3(startVector, temp)) 
        return GLKQuaternionMakeWithAngleAndAxis(PI, 1, 0, 0);
    
    temp = GLKVector3CrossProduct(startVector, endVector);
    float d = GLKVector3DotProduct(startVector, endVector);
    float s = sqrtf((1 + d) * 2);
    
    GLKQuaternion q;
    q.x = temp.x / s;
    q.y = temp.y / s;
    q.z = temp.z / s;
    q.w = s / 2.0f;
    
    return q;
}

+ (GLKQuaternion) Rotated:(GLKQuaternion)a by:(GLKQuaternion)b
{
    GLKQuaternion q;
    q.w = a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z;
    q.x = a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y;
    q.y = a.w * b.y + a.y * b.w + a.z * b.x - a.x * b.z;
    q.z = a.w * b.z + a.z * b.w + a.x * b.y - a.y * b.x;
    
    return GLKQuaternionNormalize(q);
}

@end
