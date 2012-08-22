//
//  DSBoundingVolume.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "GLKit/GLKit.h"
#import "DSTransformation.h"
#import "DSPlane.h"
#import "DSTypes.h"
#import "DSObject.h"

@interface DSBoundingVolume : DSObject
{
    GLKVector3 m_center;
    GLfloat m_radius;
}

@property (nonatomic, readwrite) GLKVector3 Center;
@property (nonatomic, readwrite) GLfloat Radius;

//...factory method
+ (DSBoundingVolume*) create;

//...init methods
- (id) init;
- (id) initWithCenter:(GLKVector3)center andRadius:(GLfloat)radius;

//...instance methods
- (void) computeFromData:(GLfloat*)interleavedArray withElementsCount:(GLuint)elmCount usingFormat:(DSGeometryFormat)format;
- (void) transformBy:(DSTransformation*)transform toVolume:(DSBoundingVolume**)result;
- (int) wichSideOfPlane:(DSPlane*)input;
- (BOOL) testIntersectionWithRayHavingOrigin:(GLKVector3)origin andDirection:(GLKVector3)direction;
- (BOOL) testIntersectionWithVolume:(DSBoundingVolume*)input;
- (void) copyFrom:(DSBoundingVolume*)input;
- (void) growToContain:(DSBoundingVolume*)input;
@end
