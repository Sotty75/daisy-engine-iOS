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
#import "DSInputManager.h"
#import "DSGlobalSettings.h"
#import "SolarSystemScene.h"
#import "Chapter6Scene.h"
#import "UILayer.h"
#import "LightMaps.h"
#import "TennisTestScene.h"

@interface DSApplicationEngine : NSObject
{
    // Scenes and Cameras Collection
    NSMutableArray* m_scenes;
    NSMutableArray* m_cameras;
    
    // Daisy Engine Classes
    DSGlobalSettings *m_globalSettings;
    DSRenderer *m_renderer;
    DSInputManager *m_inputManager;
    DSResourceManager *m_resourceManager;
    DSMeshReader *m_meshReader;
    DSCamera_New *m_camera;
    
    // Application Engine Flags
    BOOL m_isDebugDrawEnabled;
}

// Initialization Methods
- (void) initializeViewport;

// Common application logic
- (void) updateAnimation:(double)appTime;
- (void) onRotate:(DSDeviceOrientation) newOrientation;
- (void) onFingerUp:(GLKVector2)location;
- (void) onFingerDown:(GLKVector2)location;
- (void) onFingerMoveFrom:(GLKVector2)oldLocation to:(GLKVector2)newLocation;

// Scene Management
- (void) addScene:(DSScene *)scene;
- (void) removeScene:(DSScene *)scene;
- (void) clearScenes;

// Cameras Management
- (void) addCamera:(DSCamera_New *)camera;
- (void) removeCamera:(DSCamera_New *)camera;
- (void) clearCameras;

// OpenGL Version Specific Methods
- (void) createRendererVersion:(DSOpenGLVersion)version ForContext:(EAGLContext *)context fromDrawable:(CAEAGLLayer*) eaglLayer;
- (void) setupRendererFlags;
- (void) render;

// Cameras Setup
- (void) setTopCamera;
- (void) setSideCamera;

@end
