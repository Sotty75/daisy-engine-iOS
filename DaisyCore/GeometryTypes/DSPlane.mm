//
//  DSPlane.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSPlane.h"

@implementation DSPlane

@synthesize Normal = m_normal;
@synthesize Constant = m_constant;

#pragma mark -
#pragma mark Initialization methods
// Initialize plane directly specifyingthe normal to the plane and a constant c
- (id) initPlaneWithNormal:(GLKVector3)normal andConstant:(GLfloat)constant
{
    if (self = [super init])
    {
        self.Normal = normal;
        self.Constant = constant;
    }
    
    return self;
}

// Initialize the plane specifying the normal to the plane and a point passing though the plane
// N(P-P0) = 0 >> NP = NP0 >> NP0 = constant
- (id) initPlaneWithNormal:(GLKVector3)normal andPoint:(GLKVector3)point
{
    if (self = [super init])
    {
        self.Normal = normal;
        self.Constant = GLKVector3DotProduct(normal, point);
    }
    
    return self;
}

// N = Cross(P1-P0,P2-P0)/Length(Cross(P1-P0,P2-P0)), c = Dot(N,P0) where
// P0, P1, P2 are points on the plane.
- (id) initPlaneWithP0:(GLKVector3)p0 withP1:(GLKVector3)p1 withP2:(GLKVector3)p2
{
    if (self = [super init])
    {
        self.Normal = GLKVector3Normalize(GLKVector3CrossProduct(GLKVector3Subtract(p1, p0), GLKVector3Subtract(p2, p0)));
        self.Constant = GLKVector3DotProduct(self.Normal, p1);
    }
    
    return self;
}


#pragma mark -
#pragma mark Instance Methods

// Compute d = Dot(N,P)-c where N is the plane normal and c is the plane
// constant.  This is a signed distance.  The sign of the return value is
// positive if the point is on the positive side of the plane, negative if
// the point is on the negative side, and zero if the point is on the
// plane.
- (GLfloat) getDistanceFromPoint:(GLKVector3)p
{
    GLfloat distance = GLKVector3DotProduct(self.Normal, p) - self.Constant;
    return distance;
}

// The "positive side" of the plane is the half space to which the plane
// normal points.  The "negative side" is the other half space.  The
// function returns +1 when P is on the positive side, -1 when P is on the
// the negative side, or 0 when P is on the plane.
- (GLint) calculateWhichSide:(GLKVector3)p
{
    
    GLfloat distance = GLKVector3DotProduct(self.Normal, p) - self.Constant;
    
    if (distance > 0)
        return 1;
    else if (distance == 0) 
        return 0;

    //...we are on the negative side
    return -1;
}


@end
