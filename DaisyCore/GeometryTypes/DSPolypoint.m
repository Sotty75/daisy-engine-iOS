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
    if (self = [super initWithArray:array elementsCount:pointsCount usingGeometryFormat:DS_GEOMETRYFORMAT_V usingGeometryType:DS_GEOMETRYTYPE_POLYPOINT])
    {
        m_interleavedArraySize = 3 * pointsCount;
        m_activePoints = pointsCount;
    }
    
    return self;
}

- (void) setActivePoints:(GLuint)activePoints
{
    if (activePoints <= m_interleavedArraySize / 3)
    {
        m_activePoints = activePoints;
    }
    else
    {
        m_activePoints = m_interleavedArraySize / 3;
    }
    
    return;
}

- (GLint) getActivePoints
{
    return m_activePoints;
}

@end
