//
//  DSVectorHelper.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSVectorHelper.h"
#

@implementation DSVectorHelper

+ (GLfloat) GLKVector2LenghtSquared:(GLKVector2)vector
{
    GLfloat lenght = GLKVector2Length(vector);
    return lenght * lenght;
}

+ (GLfloat) GLKVector3LenghtSquared:(GLKVector3)vector
{
    GLfloat lenght = GLKVector3Length(vector);
    return lenght * lenght;
}
@end
