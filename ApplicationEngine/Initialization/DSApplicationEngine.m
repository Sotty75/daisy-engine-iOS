//
//  DSApplicationEngine.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/23/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSApplicationEngine.h"

@implementation DSApplicationEngine

- (void) createRendererVersion:(DSOpenGLVersion)version ForContext:(EAGLContext *)context fromDrawable:(CAEAGLLayer*) eaglLayer
{
    m_globalSettings.ScreenWidth = [eaglLayer frame].size.width;
    m_globalSettings.ScreenHeight = [eaglLayer frame].size.height;

    [self initializeViewport];

    // Pass the surfaces to the rendering engine
    if (version == OpenGLES11)
    {
        m_renderer = (DSRenderer *)[DSOpenGLES2Renderer getInstance];
        [m_renderer createRendererForContext:context fromDrawable:eaglLayer];
    }
    else if (version == OpenGLES20)
    {        
        m_renderer = (DSRenderer *)[DSOpenGLES2Renderer getInstance];
        [m_renderer createRendererForContext:context fromDrawable:eaglLayer];
    }
    
    // ...additional rederer setup code
    [self setupRendererFlags];
    
    // attach the camera and attach it to the renderer

    m_camera = [[DSCamera_New alloc] init];
    
    [self setTopCamera];
    // [self setSideCamera];
    
    DSCamera_New *orthoCamera = [[DSCamera_New alloc] init];
    [orthoCamera setLocation:GLKVector3Make(0, 0, -1.5)];
    [orthoCamera setAxesDirection:GLKVector3Make(0, 0, -1)
                              up:GLKVector3Make(0, 1, 0)
                           right:GLKVector3Make(1, 0, 0)];
    
    [m_camera setCameraMode:DS_CAMERA_MODE_PERSPECTIVE];
    [orthoCamera setCameraMode:DS_CAMERA_MODE_ORTHOGRAPHIC];
    
    [self addCamera:m_camera];
    [self addCamera:orthoCamera];
    
    [m_camera release];
    [orthoCamera release];
    
    TennisTestScene *testScene = [[TennisTestScene alloc] init];
    [self addScene:testScene];
    [testScene release];

    /*
    UILayer *uiScene = [[UILayer alloc] init];
    [self addScene:uiScene];
    [uiScene release];
    */
    
    /*********************************************************
    Chapter6Scene *testScene = [[Chapter6Scene alloc] init];
    [self addScene:testScene];
    [testScene release];
     
    LightMaps *testScene = [[LightMaps alloc] init];
    [self addScene:testScene];
    [testScene release];
    **********************************************************/
    
}

// ...start rendering the required scene
- (void) render
{
    if (m_scenes != nil && [m_scenes count] > 0)
    {
        
        [m_renderer setBackgroundColor:GLKVector4Make(0.1, 0.1, 0.1, 1.0)];
        [m_renderer clearAllRenderBuffers];
        
        if ([m_renderer beginScene])
        {
            
            for (int currentIndex = 0; currentIndex < [m_scenes count]; currentIndex++)
            {
                DSScene *currentScene = [m_scenes objectAtIndex:currentIndex];
                DSCamera_New *currentCamera = [m_cameras objectAtIndex:currentIndex];

                [m_renderer setCamera:currentCamera];
                [m_renderer drawScene:[currentScene getRootNode]];
                
                
                if (m_isDebugDrawEnabled)
                {
                    if (currentScene.PhysicsWorld != nil)
                        [currentScene.PhysicsWorld debugDraw];
                }
                
            }
        }
        
        [m_renderer presentRenderBuffer];        
        [m_renderer discardAllRenderBuffers];
    }
    
    return;
}

- (void) updateAnimation:(double)appTime
{
    [self updateCameraStatus];
    
    if (m_scenes != nil && [m_scenes count] > 0)
    {
        
        for (int currentIndex = 0; currentIndex < [m_scenes count]; currentIndex++)
        {
            DSScene *currentScene = [m_scenes objectAtIndex:currentIndex];
            DSCamera_New *currentCamera = [m_cameras objectAtIndex:currentIndex];
            
            // set the camera to use for the current scene
            [m_renderer setCamera:currentCamera];
            
            // update the physics simulation
            [currentScene updateWorld];
            
            //...just in this case we call the update scene methods (the UpdateGS method should be called
            // on cammera change and eventually from a node controller
            [[currentScene getRootNode] updateGeometryStateWithTime:appTime isInitiator:true];
            [[currentScene getRootNode] updateRenderState:nil andLightStack:nil];
        }
    }
}

- (void) onFingerUp:(GLKVector2)location
{
    for (DSInputController* controller in m_inputManager.Controllers)
    {
        [controller onFingerUp:location];
    }
}

- (void) onFingerDown:(GLKVector2)location
{
    for (DSInputController* controller in m_inputManager.Controllers)
    {
        [controller onFingerDown:location];
    }
}

- (void) onFingerMoveFrom:(GLKVector2)oldLocation to:(GLKVector2)newLocation
{
 
    for (DSInputController* controller in m_inputManager.Controllers)
    {
        [controller onFingerMoveFrom:oldLocation to:newLocation];
    }
}

// On Device Rotation do nothing.
-(void) onRotate:(DSDeviceOrientation) newOrientation
{
    for (DSInputController* controller in m_inputManager.Controllers)
    {
        [controller onRotate:newOrientation];
    }
    return;
}



- (void) setupRendererFlags
{
    // Bullet Physics Draw Flags
    m_isDebugDrawEnabled = NO;
    
    // Renderer Draw Flags
    m_renderer.AllowAlphaState = YES;
    m_renderer.AllowColors = NO;
    m_renderer.AllowFogState = NO;
    m_renderer.AllowGlobalState = YES;
    m_renderer.AllowCullState = YES;
    m_renderer.AllowLighting = YES;
    m_renderer.AllowMaterialState = YES;
    m_renderer.AllowNormals = YES;
    m_renderer.AllowShadingState = YES;
    m_renderer.AllowTangents = YES;
    m_renderer.AllowTextures = YES;
    m_renderer.AllowWorldTransform = YES;
    m_renderer.AllowZBufferState = YES;
    
    return;
}

#pragma mark -
#pragma mark Scenes Management

- (void) addScene:(DSScene *)scene
{
    //...unload current scene from GPU cache and memory
    [m_scenes addObject:scene];
    
    // Cache the scene primitives into GPU
    [m_renderer cacheScene:[scene getRootNode]];

    return;
}

- (void) removeScene:(DSScene *)scene
{
    GLuint targetIndex = -1;
    
    for (DSScene *currentScene in m_scenes)
    {
        targetIndex++;
        
        if ([currentScene isEqual:scene])
            break;

    }
    
    [m_scenes removeObjectAtIndex:targetIndex];
    
    return;
}

- (void) clearScenes
{
    [m_scenes removeAllObjects];
    
    return;
}

#pragma mark -
#pragma mark Cameras Management
- (void) addCamera:(DSCamera_New *)camera
{
    //...unload current scene from GPU cache and memory
    [m_cameras addObject:camera];
    
    return;
}

- (void) removeCamera:(DSCamera_New *)camera
{
    GLuint targetIndex = -1;
    
    for (DSCamera_New *currentCamera in m_cameras)
    {
        targetIndex++;
        
        if ([currentCamera isEqual:camera])
            break;
    }
    
    [m_cameras removeObjectAtIndex:targetIndex];
    
    return;
}

- (void) clearCameras
{
    [m_cameras removeAllObjects];
    
    return;
}

- (void) initializeViewport
{
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    
    settings.CurrentViewport->ClearColor = GLKVector3Make(1.0, 1.0, 1.0);
    settings.CurrentViewport->ViewportSize = GLKVector2Make(settings.ScreenWidth,settings.ScreenHeight);
    settings.CurrentViewport->LowerLeft = GLKVector2Make(0, 0);
}

- (void) updateCameraStatus
{
    //...get updated camera info
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    GLKVector2 size = settings.CurrentViewport->ViewportSize;
    GLKVector2 lowerLeft = settings.CurrentViewport->LowerLeft;
    GLfloat h = 4.0f * size.y / size.x;
    
    for (DSCamera_New *currentCamera in m_cameras)
    {
        if (currentCamera.CameraMode == DS_CAMERA_MODE_ORTHOGRAPHIC)
        {
            [currentCamera setFrustumDMin:-100 DMax:100 UMin:-(size.y)/2 UMax:(size.y)/2 RMin:-(size.x)/2 RMax:(size.x)/2];
        }
        else
        {
            [currentCamera setFrustumDMin:4 DMax:100 UMin:-h/2 UMax:h/2 RMin:-2 RMax:2];
        }
        
        [currentCamera setViewPortOriginX:lowerLeft.x OriginY:lowerLeft.y Width:size.x Height:size.y];
    }
}

- (void) setTopCamera
{
 /*
    [m_camera setLocation:GLKVector3Make(0, 50, 0)];
    [m_camera setAxesDirection:GLKVector3Make(0, -1, 0)
                            up:GLKVector3Make(-1, 0, 0)
                         right:GLKVector3Make(0, 0, 1)];
*/

   [m_camera setFrameLocation:GLKVector3Make(35, 30, 20) withTarget:GLKVector3Make(7, 0, +5) withRoll:0.0f];

}

- (void) setSideCamera
{
    [m_camera setLocation:GLKVector3Make(0, 0, 100)];
    [m_camera setAxesDirection:GLKVector3Make(0, 0, -1)
                              up:GLKVector3Make(0, 1, 0)
                           right:GLKVector3Make(1, 0, 0)];
}

/*  Planets Scene Camera Setup
- (void) setTopCamera
{
    [m_camera setLocation:GLKVector3Make(0, 10, 0)];
    [m_camera setAxesDirection:GLKVector3Make(0, -1, 0)
                            up:GLKVector3Make(0, 0, -1)
                         right:GLKVector3Make(1, 0, 0)];
}

- (void) setSideCamera
{
    [m_camera setLocation:GLKVector3Make(0, 0, 7)];
    [m_camera setAxesDirection:GLKVector3Make(0, 0, -1)
                            up:GLKVector3Make(0, 1, 0)
                         right:GLKVector3Make(1, 0, 0)];
}
*/

#pragma mark -
#pragma mark Initialization Methods

- (id) init
{
    if (self = [super init])
    {
        // Initialize application managers
        m_globalSettings = [DSGlobalSettings getInstance];
        m_inputManager = [DSInputManager getInstance];
        m_resourceManager = [DSResourceManager getInstance];
        m_inputManager = [DSInputManager getInstance];
        m_meshReader = [[DSMeshReader alloc] init];
        
        // Initialize cameras array
        m_cameras = [[NSMutableArray alloc] init];
        
        // Initialize scene
        m_scenes = [[NSMutableArray alloc] init];
    }
        
    return self;
}

- (void) dealloc
{
    [m_renderer release];
    [m_resourceManager release];
    [m_meshReader release];
    [m_scenes release];
    [m_cameras release];
    [super dealloc];
}

@end
