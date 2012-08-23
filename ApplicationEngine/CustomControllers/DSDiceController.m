//
//  DSDiceController.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSDiceController.h"

@implementation DSDiceController

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init])
    {
        DSGlobalSettings *settings = [DSGlobalSettings getInstance];
        
        m_trackballRadius = settings.ScreenWidth/3;
        GLKVector2 screenSize = GLKVector2Make(settings.ScreenWidth, settings.ScreenHeight);
        m_centerPoint = GLKVector2MultiplyScalar(screenSize, 0.5);
        m_orientation = GLKQuaternionMakeWithMatrix3(GLKMatrix3Identity);
        m_previousOrientation = GLKQuaternionMakeWithMatrix3(GLKMatrix3Identity);
    }
    
    return self;
}

- (void) dealloc
{
    [super dealloc];
}

#pragma mark -
#pragma mark Input Processing Methods
- (void) onFingerUp:(GLKVector2)location
{
    m_spinning = NO;
}

- (void) onFingerDown:(GLKVector2)location
{
    m_fingerStart = location;
    m_previousOrientation = m_orientation;
    m_spinning = YES;
}

- (void) onFingerMoveFrom:(GLKVector2)oldLocation to:(GLKVector2)newLocation
{
    if (m_spinning)
    {
        GLKVector3 start = [self mapToSphere:m_fingerStart];
        GLKVector3 end = [self mapToSphere:newLocation];
        GLKQuaternion delta = [DSQuaternionHelper CreateFromVector:start toVector:end];
        m_orientation = [DSQuaternionHelper Rotated:delta by:m_previousOrientation];
    }
}

- (GLKVector3) mapToSphere:(GLKVector2)touchpoint
{
    GLKVector2 p = GLKVector2Subtract(touchpoint, m_centerPoint);
    p.y = -p.y;
    
    const float radius = m_trackballRadius;
    const float safeRadius = radius-1;
    
    if (GLKVector2Length(p) > safeRadius)
    {
        float theta = atan2(p.y, p.x);
        p.x = safeRadius * cos(theta);
        p.y = safeRadius * sin(theta);
    }
    
    float z = sqrt(radius * radius - [DSVectorHelper GLKVector2LenghtSquared:p]);
    GLKVector3 mapped = GLKVector3Make(p.x, p.y, z);
    
    return GLKVector3DivideScalar(mapped, radius);
}

#pragma mark -
#pragma mark Attached Controllers Update
- (void) updateWithTime:(double)appTime
{
    if (self.Object != nil)
    {
        DSGeometry_New* controlledGeometry = (DSGeometry_New*)self.Object;
        controlledGeometry.LocalTransform.Rotate = GLKMatrix3MakeWithQuaternion(m_orientation);
    }
    return;
}

@end
