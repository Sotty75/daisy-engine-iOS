//
//  DSRenderer.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/30/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import <GLKit/GLKit.h>
#import "DSObject.h"
#import "DSStack.h"
#import "DSRedundantCallsFilter.h"

@class DSSpatial;
@class DSCamera_New;
@class DSNode;
@class DSLight;
@class DSGeometry;
@class DSEffect;
@class DSGlobalEffect;
@class DSZBufferState;
@class DSAlphaState;
@class DSMaterialState;
@class DSFogState;
@class DSCullState;
@class DSShadingState;
@class DSTexture;
@class DSProgramShader;


@interface DSRenderer : DSObject
{
    //...redundant calls optimizer
    DSRedundantCallsFilter *m_redundantCallsFilter;
    
    //...window parameters
    GLint m_width;
    GLint m_height;
    GLKVector4 m_backgroundColor;
    
    //...current font for text drawing
    GLint m_fontID;
    
    //...textures and lights
    GLint m_maxTextures;
    GLint m_maxLights;
    
    //...current camera
    DSCamera_New *m_camera;
    GLKMatrix4 m_projectionMatrix;
    
    //...single-pass / multi-pass drawing
    DSNode* m_node;
    DSEffect* m_localEffect;
    DSGlobalEffect* m_globalEffect;
    DSGeometry* m_geometry;
    DSProgramShader* m_localShader;
    GLboolean m_drawDeferred;
    GLboolean m_useGlobalEffectShader;
    GLboolean m_useGlobalEffectCamera;
    GLint m_deferredQuantity;
    DSStack *m_effectsList;
    
    //...draw primitive flags
    GLboolean m_allowGlobalState;
    GLboolean m_allowLighting;
    GLboolean m_allowNormals;
    GLboolean m_allowColors;
    GLboolean m_allowTangents;
    GLboolean m_allowTextures;
    GLboolean m_allowWorldTransform;
    
    //...enable states flags
    GLboolean m_allowZBufferState;
    GLboolean m_allowAlphaState;
    GLboolean m_allowMaterialState;
    GLboolean m_allowFogState;
    GLboolean m_allowCullState;
    GLboolean m_allowShadingState;
}

@property (nonatomic, strong) DSCamera_New *Camera;
@property (nonatomic, strong) DSEffect *LocalEffect;
@property (nonatomic, strong) DSProgramShader *LocalShader;
@property (nonatomic, strong) DSGeometry *Geometry;
@property (nonatomic, strong) DSStack *EffectsList;

//..draw primitive flags properties
@property (nonatomic, readwrite) GLboolean AllowGlobalState;
@property (nonatomic, readwrite) GLboolean AllowLighting;
@property (nonatomic, readwrite) GLboolean AllowNormals;
@property (nonatomic, readwrite) GLboolean AllowColors;
@property (nonatomic, readwrite) GLboolean AllowTangents;
@property (nonatomic, readwrite) GLboolean AllowTextures;
@property (nonatomic, readwrite) GLboolean AllowWorldTransform;

//..state flags properties
@property (nonatomic, readwrite) GLboolean AllowZBufferState;
@property (nonatomic, readwrite) GLboolean AllowAlphaState;
@property (nonatomic, readwrite) GLboolean AllowMaterialState;
@property (nonatomic, readwrite) GLboolean AllowFogState;
@property (nonatomic, readwrite) GLboolean AllowCullState;
@property (nonatomic, readwrite) GLboolean AllowShadingState;

//..render buffer clear color
@property (nonatomic, readwrite) GLKVector4 RenderBufferClearColor;

// Singleton Instance
+ (DSRenderer *) getInstance;

//...windows parameters
- (GLint) getWidth;
- (GLint) getHeight;

//...background color get/set
- (void) setBackgroundColor:(GLKVector4)color;
- (GLKVector4) getBackgroundColor;

//...text drawing
- (GLint) loadFont:(NSString*)faceName withSize:(GLint)size isBold:(BOOL)bold isItalic:(BOOL)italic;
- (void) unloadFont:(GLint)fontID;
- (void) selectFont:(GLint)fontID;
- (void) drawText:(NSString*)text atXPos:(GLint)xPos atYPos:(GLint)yPos withColor:(GLKVector4)color;

//...rendering camera
- (void) setCamera:(DSCamera_New *)camera;
- (DSCamera_New*) getCamera;

//...full window buffer operations
- (void) clearColorRenderBuffer;
- (void) clearDepthRenderBuffer;
- (void) clearStencilRenderBuffer;
- (void) clearAllRenderBuffers;
- (void) discardAllRenderBuffers;

//...clear the buffer in the specified subwindow
- (void) clearColorRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H ;
- (void) clearDepthRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H ;
- (void) clearStencilRenderBufferAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H ;
- (void) clearAllRenderBuffersAtXPos:(GLint)xPos atYPos:(GLint)yPos Width:(GLint)W height:(GLint)H ;

//...present the render buffer in the device display
- (void) presentRenderBuffer;

//...single-Pass Drawing
- (BOOL) beginScene;
- (void) endScene;

//...object drawing
- (void) drawScene:(DSSpatial*)scene;
- (void) drawNode:(DSNode*)node;
- (void) drawGeometry:(DSGeometry*)geometry;
- (void) drawPrimitive;
- (void) drawDeferred;

//...object caching
- (void) cacheScene:(DSSpatial*)scene;
- (void) cacheGeometry:(DSGeometry*)geometry;
- (void) cachePrimitive;
- (void) cacheColors;
- (void) cacheVertexArrayInfo;
- (void) cacheDebugInfo;
- (void) cacheTexture:(DSTexture*)texture forUnit:(int)texUnit;
- (void) cacheEffect:(DSEffect*)effect;
- (void) removeEffectFromCache;

//...number of supported textures and lights
- (GLint) getMaxTextures;
- (GLint) getMaxLights;

//...camera related methods
- (void) updateProjectionViewTransform;
- (void) updateViewportTransform;
- (void) updateFrustumTransform;

//...init method
- (id) init;
- (void) createRendererForContext:(EAGLContext *)context fromDrawable:(CAEAGLLayer*) eaglLayer;
- (void) resetDrawPrimitiveFlagsWithDeafault:(GLboolean)defaultValue;
- (void) resetAllowedRenderStatesFlagsWithDefault:(GLboolean)defaultValue;

//...draw primitive methods - set global states
- (void) setGlobalState:(NSMutableArray*)states;
- (void) setZBufferState:(DSZBufferState*)state;
- (void) setAlphaState:(DSAlphaState*)state;
- (void) setMaterialState:(DSMaterialState*)state;
- (void) setFogState:(DSFogState*)state;
- (void) setCullState:(DSCullState*)state;
- (void) setShadingState:(DSShadingState*)state;

//...draw primitive methods - pipiline...//
- (void) enableLighting;
- (void) enableTextures;
- (void) disableLighting;
- (void) disableTextures;
- (void) loadTextures;
- (void) unloadTextures;

//...draw effects methods - pure virtual
- (void) drawDarkMap;
- (void) drawLightMap;
- (void) drawEnvironmentMap;
- (void) drawGlossMap;
- (void) drawPlanarReflection;
- (void) drawPlanarShadow;
- (void) drawProjectedTexture;
- (void) drawShadowMap;
- (void) drawDebugInfo;
- (void) drawDebugLine:(GLfloat*)array withEffect:(DSEffect *)effect;

//...graphics pipeline - pure virtual methods...//
- (void) enableShader;
- (void) disableShader;
- (void) enableVertices;
- (void) enableNormals;
- (void) enableTangents;
- (void) disableVertices;
- (void) disableNormals;
- (void) disableTangents;
- (void) enableColorRGBAs;
- (void) enableColorRGBs;
- (void) disableColorRGBAs;
- (void) disableColorRGBs;
- (void) enableLight:(DSLight*)light withId:(int)i;
- (void) disableLight:(DSLight*)light withId:(int)i;
- (void) enableTangentForUnit:(int)texUnit;
- (void) disableTangentForUnit:(int)texUnit;
- (void) loadTexture:(DSTexture*)texture forUnit:(int)texUnit;
- (void) unloadTexture:(DSTexture*)texture forUnit:(int)texUnit;
- (void) enableTexture:(DSTexture*)texture forUnit:(int)texUnit;
- (void) disableTexture:(DSTexture*)texture forUnit:(int)texUnit;
- (void) setWorldTransformation;
- (void) setScreenTransformation;
- (void) restoreWorldTransformation;
- (void) restoreScreenTransformation;
- (void) drawElements;

//...texture units setup methods
- (void) setTextureEnvironment:(DSTexture*)texture;
- (void) setTextureParameters:(DSTexture *)texture;
- (void) getTextureUnitWithInt:(int)unitNumber;

//...target buffers management
- (void) enableOnScreenBuffer;
- (void) enableOffScreenBuffer;
- (void) enableResolveBuffer;

//...on after events management
- (void) onBeforeDrawElements;
- (void) onAfterDrawElements;
- (void) onAfterTexturesEnabled;
- (void) onAfterTexturesDisabled;
- (void) onAfterLightsEnabled;
- (void) onAfterLightsDisabled;
- (void) onAfterVerticesEnabled;
- (void) onAfterVerticesDisabled;
- (void) onAfterTangentsEnabled;
- (void) onAfterTangentsDisabled;
- (void) onAfterNormalsEnabled;
- (void) onAfterNormalsDisabled;

@end
