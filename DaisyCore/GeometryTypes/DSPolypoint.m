//
//  DSPolypoint.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSPolypoint.h"

@implementation DSPolypoint


- (id) initWithArray:(GLfloat*)array withPointsCount:(GLuint)pointsCount
{
    if (self = [super init])
    {
        m_interleavedArraySizeInFloats = 3 * pointsCount;
        m_activePoints = pointsCount;
        
        #pragma mark -
        #pragma mark TODO: Initialize the interleaved array of points
        
        // Initialize the geometry state and the bounding volumes
        [self initializeGeometryState];

    }
    
    return self;
}

- (void) setActivePoints:(GLuint)activePoints
{
    if (activePoints <= m_interleavedArraySizeInFloats / 3)
    {
        m_activePoints = activePoints;
    }
    else
    {
        m_activePoints = m_interleavedArraySizeInFloats / 3;
    }
    
    return;
}

- (GLint) getActivePoints
{
    return m_activePoints;
}

@end
