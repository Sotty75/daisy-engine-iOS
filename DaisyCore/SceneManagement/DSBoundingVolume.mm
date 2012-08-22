//
//  DSBoundingVolume.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBoundingVolume.h"


@implementation DSBoundingVolume

@synthesize Center = m_center;
@synthesize Radius = m_radius;

#pragma mark -
#pragma mark initialization

//...factory method
+ (DSBoundingVolume*) create
{
    return NULL;
}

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
    return YES;
}

- (void) copyFrom:(DSBoundingVolume*)input
{
    return;
}

- (void) growToContain:(DSBoundingVolume*)input
{
    return;
}


#pragma mark -
#pragma mark initializazion methods

- (id) init
{
    if (self = [super init])
    {
        m_center = GLKVector3Make(0.0f, 0.0f, 0.0f);
        m_radius = 1.0f;
    }
    
    return self;
}

- (id) initWithCenter:(GLKVector3)center andRadius:(GLfloat)radius
{
    if (self = [super init])
    {
        m_center = center;
        m_radius = radius;
    }
    
    return self;
}

@end
