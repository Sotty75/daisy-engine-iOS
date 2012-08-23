//
//  DSDiceController.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <GLKit/GLKit.h>
#import "DSInputController.h"
#import "DSVectorHelper.h"
#import "DSQuaternionHelper.h"
#import "DSGlobalSettings.h"
#import "DSGeometry_New.h"

@interface DSDiceController : DSInputController
{
    GLfloat m_trackballRadius;
    GLKVector2 m_centerPoint;
    GLKVector2 m_fingerStart;
    GLboolean m_spinning;
    GLKQuaternion m_orientation;
    GLKQuaternion m_previousOrientation;
}

- (void) onFingerUp:(GLKVector2)location;
- (void) onFingerDown:(GLKVector2)location;
- (void) onFingerMoveFrom:(GLKVector2)oldLocation to:(GLKVector2)newLocation;
- (GLKVector3) mapToSphere:(GLKVector2)touchpoint;

@end
