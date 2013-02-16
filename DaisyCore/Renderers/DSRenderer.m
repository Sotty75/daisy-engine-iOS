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
#import "DSGeometry.h"
#import "DSEffect.h"
#import "DSGlobalEffect.h"
#import "DSAlphaState.h"
#import "DSZBufferState.h"
#import "DSLight.h"


@implementation DSRenderer

@synthesize Camera = m_camera;
@synthesize LocalEffect = m_localEffect;
@synthesize LocalShader = m_localShader;
@synthesize Geometry = m_geometry;
@synthesize EffectsList = m_effectsList;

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
    [m_camera release];
    
    m_camera = camera;
    m_camera.Renderer = self;
    
    [self updateFrustumTransform];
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
- (void) discardAllRenderBuffers { return; }

//...present the render buffer in the device display
- (void) presentRenderBuffer { return; }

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
        
        //...when rendering the scene, the initial setting for the no cull flag is NO
        [scene onDrawWithRenderer:self noCullEnabled:YES];
        
        if (m_drawDeferred)
        {
            [self drawDeferred];
            m_deferredQuantity = 0;
        }
        
    }
}

- (void) drawNode:(DSNode *)node
{
    if (!m_drawDeferred)
    {
        m_node = node;
        m_globalEffect = (DSGlobalEffect*)node.Effect;
        [m_globalEffect retain];
        [m_globalEffect drawEffectWithRenderer:self];

        m_globalEffect = nil;
        m_node = nil;
    }
    else
    {
        // TODO: discussed in section 4.2.4
    }
}

- (void) drawGeometry:(DSGeometry*)geometry
{
    if (!m_drawDeferred) 
    {
        
        m_geometry = geometry;
    
        
        //...enable current shader (which will get the camera projection/orientation transforms)
        if (geometry.Effect != nil)
        {
            m_localEffect = geometry.Effect;
            [m_localEffect enableShader];
            m_localShader = m_localEffect.Shader;
        }
        
        // Update current projection view transform
        [self updateProjectionViewTransform];
        
        // Draw the geometry
        if (m_localEffect != nil)
        {
            [m_localEffect drawEffectWithRenderer:self];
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
    return;
}


#pragma mark -
#pragma mark Geometry Caching Methods
- (void) cacheScene:(DSSpatial*)scene
{
    if (scene != nil)
        [scene onCacheWithRenderer:self];
        
    return;
}


- (void) cacheGeometry:(DSGeometry*)geometry
{
    if (geometry.IsGeometryCached == NO)
    {
        m_geometry = geometry;
        m_localEffect = geometry.Effect;
        
        [self cachePrimitive];
        [self cacheColors];
        
        //...cache the local effect texture units
        GLint tMax, i;
        GLint unit = 0;
        
        if (m_localEffect != nil)
        {
            // If we are rendering the denug details, we need to cache the relevant arrays
            if (m_localEffect.ShowDebugInfo)
                [self cacheDebugInfo];
            
            //...check the number of units required is not larger than the maximum number of supported units
            tMax = [m_localEffect.Textures count];
            if (tMax >= m_maxTextures)
                tMax = m_maxTextures;
            
            for (i = 0; i < tMax; i++)
                [self cacheTexture:[m_localEffect.Textures objectAtIndex:i] forUnit:unit++];
        }
        
        //...cache the global effect texture units
        if (m_globalEffect != nil)
        {
            //...check the number of units required is not larger than the maximum number of supported units
            tMax = [m_globalEffect.Textures count];
            if (tMax >= m_maxTextures)
                tMax = m_maxTextures;
            
            for (i = 0; i < tMax; i++)
                [self cacheTexture:[m_globalEffect.Textures objectAtIndex:i] forUnit:unit++];
        }
        
        // Generate the Vertex Array Object for this geometry
        [self cacheVertexArrayInfo];
        
        m_geometry.IsGeometryCached = YES;
    }
    
    return;
}

- (void) cacheTexture:(DSTexture*)texture forUnit:(int)texUnit { return; }
- (void) cacheColors { return; }
- (void) cachePrimitive { return; }
- (void) cacheDebugInfo { return; }
- (void) cacheVertexArrayInfo { return; }

// When a node is visited during the cache logic
// we insert any bound effect into this list.
// This list will be used to build the VAOs for a given geometry
- (void) cacheEffect:(DSEffect*)effect
{
    if (self.EffectsList == nil)
    {
        self.EffectsList = [[DSStack alloc] init];
    }
    
    [self.EffectsList push:effect];
}

// When returning from the tree recursive nodes visit,
// each effect is cleared. Always remove effect at index 0.
- (void) removeEffectFromCache
{
    if ([self.EffectsList count] != 0)
        [self.EffectsList pop];
    
}

#pragma mark -
#pragma mark Draw Primitive Methods
- (void) setGlobalState:(NSMutableArray*)states
{
    DSGlobalState *currentState;
    
    // ...alpha state requires depth test to be disabled...
    // so if it is enabled we don't perform the zbuffering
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
        DSLight *currentLight = [m_geometry.Lights objectAtIndex:i];
        if (currentLight.On)
        {
            [self enableLight:currentLight withId:i];
        }
    }
    
    [self onAfterLightsEnabled];
}

- (void) disableLighting
{
    GLint quantity = [m_geometry.Lights count];
    if (quantity >= m_maxLights)
        quantity = m_maxLights;
    
    for (GLint i = 0; i < quantity; ++i)
    {
        DSLight *currentLight = [m_geometry.Lights objectAtIndex:i];
        if (currentLight.On)
        {
            [self disableLight:currentLight withId:i];
        }
    }
    
    [self onAfterLightsDisabled];
}

- (void) enableTangents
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
            [self enableTangentForUnit:unit++];
    }
    
    [self onAfterTangentsEnabled];
}

- (void) disableTangents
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
            [self disableTangentForUnit:unit++];
    }
    
    [self onAfterTangentsDisabled];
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
            [self enableTexture:[m_localEffect.Textures objectAtIndex:i] forUnit:unit++];
    }
    
    //...set the global effect texture units
    if (m_globalEffect != nil)
    {
        //...check the number of units required is not larger than the maximum number of supported units
        tMax = [m_globalEffect.Textures count];
        if (tMax >= m_maxTextures)
            tMax = m_maxTextures;
        
        for (i = 0; i < tMax; i++)
            [self enableTexture:[m_globalEffect.Textures objectAtIndex:i] forUnit:unit++];
    }
    
    [self onAfterTexturesEnabled];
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
            [self disableTexture:[m_localEffect.Textures objectAtIndex:i] forUnit:unit++];
    }
    
    //...set the global effect texture units
    if (m_globalEffect != nil)
    {
        //...check the number of units required is not larger than the maximum number of supported units
        tMax = [m_globalEffect.Textures count];
        if (tMax >= m_maxTextures)
            tMax = m_maxTextures;
        
        for (i = 0; i < tMax; i++)
            [self disableTexture:[m_globalEffect.Textures objectAtIndex:i] forUnit:unit++];
    }
    
    [self onAfterTexturesDisabled];
}

- (void) loadTextures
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
            [self loadTexture:[m_localEffect.Textures objectAtIndex:i] forUnit:unit++];
    }
    
    //...set the global effect texture units
    if (m_globalEffect != nil)
    {
        //...check the number of units required is not larger than the maximum number of supported units
        tMax = [m_globalEffect.Textures count];
        if (tMax >= m_maxTextures)
            tMax = m_maxTextures;
        
        for (i = 0; i < tMax; i++)
            [self loadTexture:[m_globalEffect.Textures objectAtIndex:i] forUnit:unit++];
    }
}

- (void) unloadTextures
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
            [self unloadTexture:[m_localEffect.Textures objectAtIndex:i] forUnit:unit++];
    }
    
    //...set the global effect texture units
    if (m_globalEffect != nil)
    {
        //...check the number of units required is not larger than the maximum number of supported units
        tMax = [m_globalEffect.Textures count];
        if (tMax >= m_maxTextures)
            tMax = m_maxTextures;
        
        for (i = 0; i < tMax; i++)
            [self unloadTexture:[m_globalEffect.Textures objectAtIndex:i] forUnit:unit++];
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
- (void) updateProjectionViewTransform { return; }
- (void) updateViewportTransform { return; }
- (void) updateFrustumTransform { return; }

//...pipeline - pure virtual methods...all stubbed for implementation in derived class...//
- (void) enableShader { return; }
- (void) disableShader { return; }
- (void) enableLight:(DSLight*)light withId:(int)i { return; }
- (void) disableLight:(DSLight*)light withId:(int)i { return; }
- (void) enableVertices { return; }
- (void) enableNormals { return; }
- (void) disableVertices { return; }
- (void) disableNormals { return; }
- (void) enableColorRGBAs { return; }
- (void) enableColorRGBs { return; }
- (void) disableColorRGBAs { return; }
- (void) disableColorRGBs { return; }
- (void) loadTexture:(DSTexture*)texture forUnit:(int)texUnit { return; }
- (void) unloadTexture:(DSTexture*)texture forUnit:(int)texUnit { return; }
- (void) enableTexture:(DSTexture*)texture forUnit:(int)texUnit { return; }
- (void) disableTexture:(DSTexture*)texture forUnit:(int)texUnit { return; }
- (void) enableTangentForUnit:(int)texUnit { return; };
- (void) disableTangentForUnit:(int)texUnit { return; };
- (void) setWorldTransformation { return; }
- (void) setScreenTransformation { return; }
- (void) restoreWorldTransformation { return; }
- (void) restoreScreenTransformation { return; }
- (void) drawElements { return; }
- (void) setTextureEnvironment:(DSTexture*)texture { return; }
- (void) setTextureParameters:(DSTexture *)texture { return; }
- (void) getTextureUnitWithInt:(int)unitNumber { return; }

//...draw effects methods - pure virtual
- (void) drawBumpMap { return; }
- (void) drawEnvironmentMap { return; }
- (void) drawDarkMap { return; }
- (void) drawLightMap { return; }
- (void) drawGlossMap { return; }
- (void) drawPlanarReflection { return; }
- (void) drawPlanarShadow { return; }
- (void) drawProjectedTexture { return; }
- (void) drawQuad { return; }
- (void) drawDebugInfo { return; }
- (void) drawDebugLine:(GLfloat*)array withEffect:(DSEffect *)effect { return; }

//...draw global effects methods - pure virtual
- (void) drawShadowMap { return; }

#pragma mark -
#pragma mark Frame Buffers Management
- (void) enableOnScreenBuffer { return; }
- (void) enableOffScreenBuffer { return; }
- (void) enableResolveBuffer { return; }

#pragma mark -
#pragma mark On Before/After Pipeline Events Methods

- (void) onBeforeDrawElements { return; }
- (void) onAfterDrawElements { return; }
- (void) onAfterTexturesEnabled { return; }
- (void) onAfterTexturesDisabled { return; }
- (void) onAfterLightsEnabled { return; }
- (void) onAfterLightsDisabled { return; }
- (void) onAfterVerticesEnabled { return; }
- (void) onAfterVerticesDisabled { return; }
- (void) onAfterTangentsEnabled { return; }
- (void) onAfterTangentsDisabled { return; }
- (void) onAfterNormalsEnabled { return; }
- (void) onAfterNormalsDisabled { return; }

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
    [m_localShader release];
    [m_effectsList release];
    
    [super dealloc];
}

static DSRenderer *instance = nil;

+ (DSRenderer *) getInstance
{
	@synchronized (self)
    {
		if (instance == nil)
        {
			instance = [[self alloc] init];
		}
	}
	
	return instance;
}


@end
