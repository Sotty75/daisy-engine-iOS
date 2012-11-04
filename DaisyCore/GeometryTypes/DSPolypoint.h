//
//  DSPolypoint.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGeometry.h"

@interface DSPolypoint : DSGeometry
{
@protected
    GLint m_activePoints;
}

- (id) initWithArray:(GLfloat*)array withPointsCount:(GLuint)pointsCount;
- (void) setActivePoints:(GLuint)activePoints;
- (GLint) getActivePoints;

@end
