//
//  DSSphereBoundingVolume.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSSphereBoundingVolume.h"
#import "DSGeometry.h"

@implementation DSSphereBoundingVolume

//...instance methods for sphere bounding volumes
- (void) computeFromGeometry:(DSGeometry*)geometry
{
    self.Center = GLKVector3Make(0, 0, 0);
    self.Radius = 0.0f;
    
    //...go through each vertex in the interleaved array
    int interleavedArrayIndex = 0;
    for (int currentElement = 0; currentElement < geometry.VertexCount; ++currentElement)
    {
        self.Center = GLKVector3Add(self.Center,
                                             GLKVector3Make(geometry.InterleavedArray[interleavedArrayIndex + 0],
                                                            geometry.InterleavedArray[interleavedArrayIndex + 1],
                                                            geometry.InterleavedArray[interleavedArrayIndex + 2]));
  
        
        switch (geometry.GeometryFormat)
        {
            case DS_GEOMETRYFORMAT_V3:
                interleavedArrayIndex += 3;
                break;
            default:
                interleavedArrayIndex += geometry.Stride / sizeof(GLfloat);
                break;
        }
    }
    
    // calculate the center
    self.Center = GLKVector3DivideScalar(self.Center, geometry.VertexCount);
    
    // go through each vertex a second time and for each vertex calculate the distance from the center
    interleavedArrayIndex = 0;
    for (int currentElement = 0; currentElement < geometry.VertexCount; ++currentElement)
    {
        GLKVector3 currentVertex = GLKVector3Make(geometry.InterleavedArray[interleavedArrayIndex + 0],
                                                  geometry.InterleavedArray[interleavedArrayIndex + 1],
                                                  geometry.InterleavedArray[interleavedArrayIndex + 2]);
        
        GLfloat currentVertexDistanceFromCenter = fabsf(GLKVector3Distance(currentVertex, self.Center));
        if (currentVertexDistanceFromCenter > self.Radius)
        {
            self.Radius = currentVertexDistanceFromCenter;
        }
        
        switch (geometry.GeometryFormat)
        {
            case DS_GEOMETRYFORMAT_V3:
                interleavedArrayIndex += 3;
                break;
            default:
                interleavedArrayIndex += geometry.Stride / sizeof(GLfloat);
                break;
        }
    }
    
    return;
}

- (DSBoundingVolume*) transformBy:(DSTransform*)transform;
{
    DSBoundingVolume *result = [[DSBoundingVolume alloc] init];
    result.Center = [transform applyForward:self.Center];
    result.Radius = self.Radius*[transform getUniformScaleTransform];
    
    return result;
}

- (int) wichSideOfPlane:(DSPlane*)input
{
    return [input calculateWhichSide:self.Center];
}

- (BOOL) testIntersectionWithRayHavingOrigin:(GLKVector3)origin andDirection:(GLKVector3)direction
{
    GLKVector3 normalizedCenter = GLKVector3Normalize(GLKVector3Subtract(self.Center, origin));
    GLKVector3 normalizedDirection = GLKVector3Normalize(direction);
    
    GLfloat sinTheta = GLKVector3Length(GLKVector3CrossProduct(normalizedCenter, normalizedDirection));
    GLfloat distance = GLKVector3Length(GLKVector3Subtract(self.Center, origin))*sinTheta;
    
    if (distance > self.Radius)
        return NO;
    
    return YES;
}

// Returns YES if the current bounding sphere and the input one are intersecting
- (BOOL) testIntersectionWithVolume:(DSBoundingVolume*)input
{
    GLfloat distanceBetweenCenters = GLKVector3Length(GLKVector3Subtract(input.Center, self.Center));
    
    if (distanceBetweenCenters > (input.Radius + self.Radius))
        return NO;
    
    return YES;
}

// copy the bounding sphere information from the another one
- (void) copyFrom:(DSBoundingVolume*)input
{
    self.Center = input.Center;
    self.Radius = input.Radius;
}

// alter the radius of the bounding sphere to also include the next sphere
- (void) growToContain:(DSSphereBoundingVolume*)input
{
    GLfloat distanceBetweenCenters = GLKVector3Length(GLKVector3Subtract(input.Center, self.Center));
    
    if (distanceBetweenCenters + input.Radius > self.Radius)
        self.Radius = distanceBetweenCenters + input.Radius;
}


@end
