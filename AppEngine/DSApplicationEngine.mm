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
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    settings.ScreenWidth = [eaglLayer frame].size.width;
    settings.ScreenHeight = [eaglLayer frame].size.height;
    
    m_trackballRadius = settings.ScreenWidth/3;
    m_screenSize = GLKVector2Make(settings.ScreenWidth, settings.ScreenHeight);
    m_centerPoint = GLKVector2MultiplyScalar(m_screenSize, 0.5);
    m_meshReader = [[DSMeshReader alloc] init];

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
    
    [self setupRendererFlags];
    
    // create the camera and attach it to the renderer
    m_camera = [[DSCamera_New alloc] init];
    [m_renderer setCamera:m_camera];
    [m_camera setLocation:GLKVector3Make(0, 0, -2)];
    [m_camera setAxesDirection:GLKVector3Make(0, 0, -1)
                            up:GLKVector3Make(0, 1, 0)
                         right:GLKVector3Make(1, 0, 0)];
    
    // setup the root scene
    Chapter6Scene *ch6 = [[Chapter6Scene alloc] init];
    [self setScene:ch6];
    [ch6 release];
    
    m_resourceManager = [DSResourceManager getInstance];
}

// ...start rendering the required scene
- (void) render
{
    if (m_scene != nil)
    {
        [m_renderer setBackgroundColor:GLKVector4Make(1.0, 1.0, 1.0, 1.0)];
        [m_renderer clearAllRenderBuffers];
        
        if ([m_renderer beginScene]) 
        {
            
            [self updateVisual];
            [self updateCameraStatus];
            [m_renderer drawScene:[m_scene getRootNode]];
        }
        
        [m_renderer discardAllRenderBuffers];
    }
    
    return;
}

- (void) updateAnimation:(GLfloat) timeStep
{
    if (m_animation->m_isActive)
    {
        m_animation->m_elapsed += timeStep;
        if (m_animation->m_elapsed > m_animation->m_duration)
        {
            m_animation->m_isActive = false;
        }
    }
 
    if (m_scene != nil)
    {
        //...just in this case we call the update scene methods (the UpdateGS method should be called
        // on cammera change and eventually from a node controller
        [[m_scene getRootNode] updateGeometryStateWithTimeStep:timeStep isInitiator:true];
        [[m_scene getRootNode] updateRenderState:nil andLightStack:nil];
    }
}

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

// On Device Rotation do nothing.
-(void) onRotate:(DSDeviceOrientation) newOrientation
{
    return;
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

- (void) updateVisual
{    
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    
    settings.CurrentVisual->Color = m_spinning ?  GLKVector3Make(1, 1, 1) : GLKVector3Make(0.75, 0.75, 0.75);
    settings.CurrentVisual->ViewportSize = GLKVector2Make(m_screenSize.x, m_screenSize.y);
    settings.CurrentVisual->LowerLeft = GLKVector2Make(0, 48);
    settings.CurrentVisual->Orientation = m_orientation;
}


- (void) updateCameraStatus
{
    //...get updated camera info
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    GLKVector2 size = settings.CurrentVisual->ViewportSize;
    GLKVector2 lowerLeft = settings.CurrentVisual->LowerLeft;
    GLfloat h = 4.0f * size.y / size.x;
    
    //...update the camera status (viewport and frustum)
    [m_camera setFrustumDMin:5 DMax:10 UMin:-h/2 UMax:h/2 RMin:-2 RMax:2];
    [m_camera setViewPortOriginX:lowerLeft.x OriginY:lowerLeft.y Width:size.x Height:size.y];        
}

- (void) setupRendererFlags
{
    m_renderer.AllowAlphaState = NO;
    m_renderer.AllowColors = YES;
    m_renderer.AllowFogState = NO;
    m_renderer.AllowGlobalState = YES;
    m_renderer.AllowCullState = NO;
    m_renderer.AllowLighting = YES;
    m_renderer.AllowMaterialState = YES;
    m_renderer.AllowNormals = YES;
    m_renderer.AllowShadingState = YES;
    m_renderer.AllowTextures = YES;
    m_renderer.AllowWorldTransform = YES;
    m_renderer.AllowZBufferState = YES;
    
    return;
}

// Scene Management
- (void) setScene:(DSScene *)scene
{
    [scene retain];
    [m_scene release];
    m_scene = scene;
    
    return;
}

- (id) init
{
    if (self = [super init])
    {
        m_orientation = GLKQuaternionIdentity;
        m_previousOrientation = GLKQuaternionIdentity;
        m_spinning = false;
        m_animation = [[DSAnimation alloc] init];
        m_animation->m_isActive = false;
    }
    
    return self;
}

- (void) dealloc
{
    [m_animation release];
    [m_renderer release];
    [m_resourceManager release];
    [m_meshReader release];
    [m_scene release];
    [m_camera release];
    [super dealloc];
}

@end
