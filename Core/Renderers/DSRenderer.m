//
//  DSRenderer.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/30/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSRenderer.h"
#import "DSNode.h"
#import "DSCamera_New.h"
#import "DSGeometry_New.h"
#import "DSZBufferState.h"
#import "DSLight_New.h"


@implementation DSRenderer

@synthesize Camera = m_camera;
@synthesize LocalEffect = m_localEffect;
@synthesize Geometry = m_geometry;

@synthesize AllowGlobalState = m_allowGlobalState;
@synthesize AllowZBufferState = m_allowZBufferState;
@synthesize AllowAlphaState = m_allowAlphaState;
@synthesize AllowMaterialState = m_allowMaterialState;
@synthesize AllowFogState = m_allowFogState;
@synthesize AllowCullState = m_allowCullState;
@synthesize AllowShadingState = m_allowShadingState;
@synthesize AllowLighting = m_allowLighting;
@synthesize AllowNormals = m_allowNormals;
@synthesize AllowColors = m_allowColors;
@synthesize AllowTextures = m_allowTextures;
@synthesize AllowWorldTransform = m_allowWorldTransform;


//...windows parameters
- (GLint) getWidth
{
    return m_width;
}

- (GLint) getHeight
{
    return m_height;
}

//...background color access
- (void) setBackgroundColor:(GLKVector4)color
{
    m_backgroundColor = color;
    return;
}

- (GLKVector4) getBackgroundColor
{
    return m_backgroundColor;
}

//...text drawing (implemented in derived classes)
- (GLint) loadFont:(NSString*)faceName withSize:(GLint)size isBold:(BOOL)bold isItalic:(BOOL)italic { return -1; }
- (void) unloadFont:(GLint)fontID { return; }
- (void) selectFont:(GLint)fontID { return; }
- (void) drawText:(NSString*)text atXPos:(GLint)xPos atYPos:(GLint)yPos withColor:(GLKVector4)color { return; }

//...rendering camera
- (void) setCamera:(DSCamera_New *)camera
{
    [camera retain];
    m_camera = camera;
    m_camera.Renderer = self;
}

- (DSCamera_New*) getCamera
{ 
    return m_camera;
}

//...full window buffer operations
- (void) clearColorRenderBuffer { return; }
- (void) clearDepthRenderBuffer { return; }
- (void) clearStencilRenderBuffer { return; }
- (void) clearAllRenderBuffers { return; }

//...clear the buffer in the specified subwindow
- (void) clearColorRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }
- (void) clearDepthRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }
- (void) clearStencilRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }
- (void) clearAllRenderBuffersAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H { return; }

//...present the render buffer in the device display
- (void) displayRenderBuffer { return; }

//...number of supported textures and lights
- (GLint) getMaxTextures
{
    return m_maxTextures;
}

- (GLint) getMaxLights
{
    return m_maxLights;
}

#pragma mark -
#pragma mark Single Pass Rendering Methods


// ...beginScene and endScene can be used to perform operations
// before and after actually rendering the scene
- (BOOL) beginScene
{
    return YES;
}

- (void) endScene
{
    return;
}

//...object drawing
- (void) drawScene:(DSSpatial*)scene
{
    if (scene != nil)
    {
        //...before to render the scene, check if the viewport has been updated
        // if (self.Camera.IsViewportChanged)
        // {
        //   [self updateViewportTransform];
        //     self.Camera.IsViewportChanged = NO;
        // }
        
        //...before to render the scene, check if the view frustum has been updated
        // if (self.Camera.IsFrustumChanged)
        // {
        //     [self updateFrustumTransform];
        //     self.Camera.IsFrustumChanged = NO;
        // }
        
        //...when rendering the scene, the initial setting for the no cull flag is NO
        [scene onDrawWithRenderer:self noCullEnabled:YES];
        
        if (m_drawDeferred)
        {
            [self drawDeferred];
            m_deferredQuantity = 0;
        }
    }
}

- (void) drawGeometry:(DSGeometry_New*)geometry
{
    if (!m_drawDeferred) 
    {
        m_geometry = geometry;
        m_localEffect = geometry.Effect;
        
        if (m_localEffect != nil)
        {
            [m_localEffect draw];
        }
        else
        {
            [self drawPrimitive];
        }
        
        m_localEffect = nil;
        m_geometry = nil;
    }
    else
    {
        // TODO when implementing deferred geometry
    }
}

// ...drawPrimitive method, implemented in the inheriting classes
- (void) drawPrimitive
{
    if (m_allowGlobalState)
        [self setGlobalState:m_geometry.States];
    
    if (m_allowLighting)
        [self enableLighting];
    
    [self enableVertices];
    
    
    if (m_allowNormals && (m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VN || m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VNT))
        [self enableNormals];
    
    if (m_allowColors && m_localEffect != nil)  
    {
        if (m_localEffect.ColorRGBAs)
            [self enableColorRGBAs];
        else if (m_localEffect.ColorRGBs)
            [self enableColorRGBs];
    }
    
    if (m_allowTextures)
        [self enableTextures];

    if (m_allowWorldTransform)  
        [self setWorldTransformation];
    else 
        [self setScreenTransformation];

    [self drawElements];
    
    if (m_allowWorldTransform)  
        [self restoreWorldTransformation];
    else 
        [self restoreScreenTransformation];
    
    if (m_allowTextures)
        [self disableTextures];

    if (m_allowColors && m_localEffect != nil)  
    {
        if (m_localEffect.ColorRGBAs)
            [self disableColorRGBAs];
        else if (m_localEffect.ColorRGBs)
            [self disableColorRGBs];
    }
    
    if (m_allowNormals && (m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VN || m_geometry.GeometryFormat == DS_GEOMETRYFORMAT_VNT))
        [self disableNormals];

    [self disableVertices];
    
    if (m_allowLighting)
        [self disableLighting];
    
    return;
}


//...draw primitive methods
- (void) setGlobalState:(NSMutableArray*)states
{
    DSGlobalState *currentState;
    
    if (m_allowAlphaState)
    {
        currentState = [states objectAtIndex:DS_GLOBALSTATE_ALPHA];
        [self setAlphaState:(DSAlphaState*)currentState];
    }
    
    if (m_allowZBufferState)
    {
        currentState = [states objectAtIndex:DS_GLOBALSTATE_ZBUFFER];
        [self setZBufferState:(DSZBufferState*)currentState];
    }
    
    if (m_allowCullState)
    {
        currentState = [states objectAtIndex:DS_GLOBALSTATE_CULL];
        [self setCullState:(DSCullState*)currentState];
    }
    
    if (m_allowFogState)
    {
        currentState = [states objectAtIndex:DS_GLOBALSTATE_FOG];
        [self setFogState:(DSFogState*)currentState];
    }

    if (m_allowMaterialState)
    {
        currentState = [states objectAtIndex:DS_GLOBALSTATE_MATERIAL];
        [self setMaterialState:(DSMaterialState*)currentState];
    }

    if (m_allowShadingState)
    {
        currentState = [states objectAtIndex:DS_GLOBALSTATE_SHADE];
        [self setShadingState:(DSShadingState*)currentState];
    }
    
    return;
}




//...draw primitive methods - pipiline...//
- (void) enableLighting
{
    GLint quantity = [m_geometry.Lights count];
    if (quantity >= m_maxLights)
        quantity = m_maxLights;
    
    for (GLint i = 0; i < quantity; ++i)
    {
        DSLight_New *currentLight = [m_geometry.Lights objectAtIndex:i];
        if (currentLight.On)
        {
            [self enableLight:currentLight withId:i];
        }
    }
}

- (void) disableLighting
{
    GLint quantity = [m_geometry.Lights count];
    if (quantity >= m_maxLights)
        quantity = m_maxLights;
    
    for (GLint i = 0; i < quantity; ++i)
    {
        DSLight_New *currentLight = [m_geometry.Lights objectAtIndex:i];
        if (currentLight.On)
        {
            [self disableLight:currentLight withId:i];
        }
    }
}

- (void) enableTextures
{
    GLint tMax, i;
    GLint unit = 0;
    
    //...set the local effect texture units
    if (m_localEffect != nil)
    {
        //...check the number of units required is not larger than the maximum number of supported units
        tMax = [m_localEffect.Textures count];
        if (tMax >= m_maxTextures)
            tMax = m_maxTextures;
        
        for (i = 0; i < tMax; i++)
            [self enableTexture:[m_localEffect.Textures objectAtIndex:i] forUnit:unit++ WithId:i];
    }
    
    //...set the global effect texture units
    if (m_globalEffect != nil)
    {
        //...check the number of units required is not larger than the maximum number of supported units
        tMax = [m_globalEffect.Textures count];
        if (tMax >= m_maxTextures)
            tMax = m_maxTextures;
        
        for (i = 0; i < tMax; i++)
            [self enableTexture:[m_globalEffect.Textures objectAtIndex:i] forUnit:unit++ WithId:i];
    }

}

- (void) disableTextures
{
    GLint tMax, i;
    GLint unit = 0;
    
    //...set the local effect texture units
    if (m_localEffect != nil)
    {
        //...check the number of units required is not larger than the maximum number of supported units
        tMax = [m_localEffect.Textures count];
        if (tMax >= m_maxTextures)
            tMax = m_maxTextures;
        
        for (i = 0; i < tMax; i++)
            [self disableTexture:[m_localEffect.Textures objectAtIndex:i] forUnit:unit++ WithId:i];
    }
    
    //...set the global effect texture units
    if (m_globalEffect != nil)
    {
        //...check the number of units required is not larger than the maximum number of supported units
        tMax = [m_globalEffect.Textures count];
        if (tMax >= m_maxTextures)
            tMax = m_maxTextures;
        
        for (i = 0; i < tMax; i++)
            [self disableTexture:[m_globalEffect.Textures objectAtIndex:i] forUnit:unit++ WithId:i];
    }
}


#pragma mark -
#pragma marks Renderer Stubbed Methods

//...global render state setup methods
- (void) setZBufferState:(DSZBufferState*)state { return; }
- (void) setAlphaState:(DSAlphaState*)state { return; }
- (void) setMaterialState:(DSMaterialState*)state { return; }
- (void) setFogState:(DSFogState*)state { return; }
- (void) setCullState:(DSCullState*)state { return; }
- (void) setShadingState:(DSShadingState*)state { return; }

//...transform setup and renderer methods
- (void) drawDeferred { return; }
- (void) updateViewportTransform { return; }
- (void) updateFrustumTransform { return; }

//...pipeline - pure virtual methods...all stubbed for implementation in derived class...//
- (void) enableLight:(DSLight_New*)light withId:(int)i { return; }
- (void) disableLight:(DSLight_New*)light withId:(int)i { return; }
- (void) enableVertices { return; }
- (void) enableNormals { return; }
- (void) disableVertices { return; }
- (void) disableNormals { return; }
- (void) enableColorRGBAs { return; }
- (void) enableColorRGBs { return; }
- (void) disableColorRGBAs { return; }
- (void) disableColorRGBs { return; }
- (void) enableTexture:(DSTexture*)light forUnit:(int)texUnit WithId:(int)i { return; }
- (void) disableTexture:(DSTexture*)light forUnit:(int)texUnit WithId:(int)i { return; }
- (void) setWorldTransformation { return; }
- (void) setScreenTransformation { return; }
- (void) restoreWorldTransformation { return; }
- (void) restoreScreenTransformation { return; }
- (void) drawElements { return; }

#pragma mark -
#pragma mark Init Methods

//...init methods
- (id) init
{
    if (self = [super init])
    {        
        m_maxTextures = 0;
        m_maxLights = 0;
        m_drawDeferred = NO;
        m_deferredQuantity = 0;
        
        [self resetDrawPrimitiveFlagsWithDeafault:YES];
        [self resetAllowedRenderStatesFlagsWithDefault:YES];
    }
    
    return self;
}

//...renderer is created after the selected technology (ES1 vs. ES2)
- (void) createRendererForContext:(EAGLContext *)context fromDrawable:(CAEAGLLayer*) eaglLayer
{
    return;
}

- (void) resetDrawPrimitiveFlagsWithDeafault:(GLboolean)defaultValue
{
    self.AllowGlobalState = defaultValue;
    self.AllowLighting = defaultValue;
    self.AllowNormals = defaultValue;
    self.AllowColors = defaultValue;
    self.AllowTextures = defaultValue;
    self.AllowWorldTransform = defaultValue;
}

- (void) resetAllowedRenderStatesFlagsWithDefault:(GLboolean)defaultValue
{
    self.AllowAlphaState = defaultValue;
    self.AllowCullState = defaultValue;
    self.AllowFogState = defaultValue;
    self.AllowMaterialState = defaultValue;
    self.AllowShadingState = defaultValue;
    self.AllowZBufferState = defaultValue;
}

- (void) dealloc
{
    [m_camera release];
    [m_geometry release];
    [m_localEffect release];
    
    [super dealloc];
}

@end
