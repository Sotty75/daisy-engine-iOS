//
//  DSApplicationEngine.h
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/23/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import <GLKit/GLKit.h>

#import "Daisy.h"
#import "DSGlobalSettings.h"
#import "SolarSystemScene.h"
#import "Chapter6Scene.h"

@interface DSApplicationEngine : NSObject
{
    GLfloat m_trackballRadius;
    GLKVector2 m_screenSize;
    GLKVector2 m_centerPoint;
    GLKVector2 m_fingerStart;
    GLboolean m_spinning;
    GLKQuaternion m_orientation;
    GLKQuaternion m_previousOrientation;
    DSAnimation *m_animation;
    DSMeshReader *m_meshReader;
    
    // Scenes Collection
    DSScene *m_scene;
    
    // Daisy Engine Classes
    DSRenderer *m_renderer;
    DSCamera_New *m_camera;
    DSResourceManager *m_resourceManager;
}

// Common application logic
- (void) updateAnimation:(GLfloat) timeStep;
- (void) onRotate:(DSDeviceOrientation) newOrientation;
- (void) onFingerUp:(GLKVector2)location;
- (void) onFingerDown:(GLKVector2)location;
- (void) onFingerMoveFrom:(GLKVector2)oldLocation to:(GLKVector2)newLocation;

// Camera status is update by the DSApplicationEngine
- (void) updateCameraStatus;

// User Interface
- (GLKVector3) mapToSphere:(GLKVector2)touchpoint;

// Scene Management
- (void) setScene:(DSScene *)scene;

// OpenGL Version Specific Methods
- (void) createRendererVersion:(DSOpenGLVersion)version ForContext:(EAGLContext *)context fromDrawable:(CAEAGLLayer*) eaglLayer;
- (void) setupRendererFlags;
- (void) render;

@end
