//
//  DSPolyline.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSPolyline.h"

@implementation DSPolyline

@synthesize IsClosed = m_isClosed;
@synthesize IsContiguous = m_isContiguous;

#pragma mark -
#pragma mark Initialization Methods
- (id) initWithArray:(GLfloat *)array withPointsCount:(GLint)pointsCount isClosed:(BOOL)isClosedFlag isContiguous:(BOOL)isContiguous;
{
    
    if (self = [super init])
    {
        m_activePoints = pointsCount;
        m_interleavedArraySizeInFloats = 3 * pointsCount;
        
        #pragma mark -
        #pragma mark TODO: Initialize the interleaved array of points
        
        // Initialize the geometry state and the bounding volumes
        [self initializeGeometryState];

    }
    
    return self;
}

#pragma mark -
#pragma mark Instance Methods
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

- (GLuint) getActivePoints
{
    return m_activePoints;
}

- (void) setGeometryType
{
    if (self.IsContiguous)
    {
        if (self.IsClosed)
        {
            m_geometryType = DS_GEOMETRYTYPE_POLYLINE_CLOSED;
        }
        else
        {
            m_geometryType = DS_GEOMETRYTYPE_POLYLINE_OPEN;
        }
    }
    else
    {
        m_geometryType = DS_GEOMETRYTYPE_POLYLINE_SEGMENTS;
    }

    return;
}

@end
