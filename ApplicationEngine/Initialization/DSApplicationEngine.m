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
        m_renderer = (DSRenderer *)[[DSOpenGLES1Renderer alloc] init];
        [m_renderer createRendererForContext:context fromDrawable:eaglLayer];
    }
    else if (version == OpenGLES20)
    {        
        m_renderer = (DSRenderer *)[[DSOpenGLES2Renderer alloc] init];
        [m_renderer createRendererForContext:context fromDrawable:eaglLayer];
    }
    
    // ...additional rederer setup code
    [self setupRendererFlags];
    
    // attach the camera and attach it to the renderer
    [m_renderer setCamera:m_camera];
    [m_camera setLocation:GLKVector3Make(0, 0, -1.5)];
    [m_camera setAxesDirection:GLKVector3Make(0, 0, -1)
                            up:GLKVector3Make(0, 1, 0)
                         right:GLKVector3Make(1, 0, 0)];
    
    // setup the root scene
    Chapter6Scene *testScene = [[Chapter6Scene alloc] init];
    [self setScene:testScene];
    [testScene release];
}

// ...start rendering the required scene
- (void) render
{
    if (m_scene != nil)
    {
        
        [m_renderer setBackgroundColor:GLKVector4Make(0.4, 0.4, 0.4, 1.0)];
        [m_renderer clearAllRenderBuffers];
        
        if ([m_renderer beginScene])
            [m_renderer drawScene:[m_scene getRootNode]];
        
        [m_renderer discardAllRenderBuffers];
    }
    
    return;
}

- (void) updateAnimation:(double)appTime
{
    [self updateCameraStatus];
    
    if (m_scene != nil)
    {
        //...just in this case we call the update scene methods (the UpdateGS method should be called
        // on cammera change and eventually from a node controller
        [[m_scene getRootNode] updateGeometryStateWithTime:appTime isInitiator:true];
        [[m_scene getRootNode] updateRenderState:nil andLightStack:nil];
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
    
    //...update the camera status (viewport and frustum)
    [m_camera setFrustumDMin:5 DMax:100 UMin:-h/2 UMax:h/2 RMin:-2 RMax:2];
    [m_camera setViewPortOriginX:lowerLeft.x OriginY:lowerLeft.y Width:size.x Height:size.y];
}


- (void) setupRendererFlags
{
    m_renderer.AllowAlphaState = NO;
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

// Scene Management
- (void) setScene:(DSScene *)scene
{
    //...unload current scene from GPU cache and memory
    // [m_scene discard]; // TODO: implement a discard method
    [m_scene release];
    
    // Retain the new scene for subsequent use
    [scene retain];
    m_scene = scene;
    
    // Cache the scene primitives into GPU
    [m_renderer cacheScene:[m_scene getRootNode]];
    
    return;
}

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
        
        // Initialize main camera
        m_camera = [[DSCamera_New alloc] init];
        
        // Initialize Scene
        m_scene = [[DSScene alloc] init];
    }
        
    return self;
}

- (void) dealloc
{
    [m_renderer release];
    [m_resourceManager release];
    [m_meshReader release];
    [m_scene release];
    [m_camera release];
    [super dealloc];
}

@end
