//
//  DSPolyline.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGeometry_New.h"

@interface DSPolyline : DSGeometry_New
{
    GLuint m_activePoints;
    BOOL m_isClosed;
    BOOL m_isContiguous;
}

@property (nonatomic, assign) BOOL IsClosed;
@property (nonatomic, assign) BOOL IsContiguous;

- (id) initWithArray:(GLfloat *)array withPointsCount:(GLint)pointsCount isClosed:(BOOL)isClosedFlag isContiguous:(BOOL)isContiguous;
- (void) setActivePoints:(GLuint)activePoints;
- (GLuint) getActivePoints;
- (void) setGeometryType;

@end
