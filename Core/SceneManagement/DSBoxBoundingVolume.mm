//
//  DSBoxBoundingVolume.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBoxBoundingVolume.h"

@implementation DSBoxBoundingVolume

//...instance methods for box bounding volumes
- (void) computeFromData:(GLfloat*)interleavedArray withElementsCount:(GLuint)elmCount usingFormat:(DSGeometryFormat)format
{
    return;
}

- (void) transformBy:(DSTransformation*)transform toVolume:(DSBoundingVolume**)result
{
    return;
}

- (int) wichSideOfPlane:(DSPlane*)input
{
    return -1;
}

- (BOOL) testIntersectionWithRayHavingOrigin:(GLKVector3)origin andDirection:(GLKVector3)direction
{
    return NO;
}

- (BOOL) testIntersectionWithVolume:(DSBoundingVolume*)input
{
    return NO;
}

- (void) copyFrom:(DSBoundingVolume*)input
{
    return;
}

- (void) growToContain:(DSBoundingVolume*)input
{
    return;
}


@end
