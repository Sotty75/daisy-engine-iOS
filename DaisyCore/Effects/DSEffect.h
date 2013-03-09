//
//  DSEffect.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/23/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSObject.h"
#import "DSRenderer.h"
#import "DSOpenGLES2Renderer+effects2d.h"
#import "DSOpenGLES2Renderer+effects3d.h"
#import "DSTexture.h"
#import "DSProgramShader.h"
#import "DSShaderTypes.h"
#import "DSGlobalSettings.h"

typedef enum tag_DS_EFFECT_TYPE
{
    DS_EFFECT_TEXTURE,
    DS_EFFECT_VERTEX_COLOR,
    DS_EFFECT_BUMP_MAPPING,
    DS_EFFECT_ENVIRONMENT_MAP,
    DS_EFFECT_DARK_MAP,
    DS_EFFECT_LIGHT_MAP,
    DS_EFFECT_GLOSS_MAP,
    DS_EFFECT_PLANAR_REFLECTION,
    DS_EFFECT_PLANAR_SHADOW,
    DS_EFFECT_PROJECTED_TEXTURE,
    DS_EFFECT_SHADER,
    DS_EFFECT_DEBUG,
    DS_EFFECT_QUAD,
    DS_EFFECT_SHADOW_MAP,
    DS_EFFECT_TEST,
    DS_EFFECT_QUANTITY,
    DS_EFFECT_UNKNOWN
}
DS_EFFECT_TYPE;

typedef enum tag_DS_RENDER_PASS
{
    DS_RENDER_PASS_SHADOWMAP,
    DS_RENDER_PASS_FINAL,
    DS_RENDER_PASS_TEST,
    DS_RENDER_PASS_QTY,
    DS_RENDER_PASS_UNKNOWN
}
DS_RENDER_PASS;

@interface DSEffect : DSObject
{
    DS_EFFECT_TYPE m_type;
    DS_RENDER_PASS m_currentRenderPass;
    
    GLboolean m_isCached;
    GLuint m_colorsArraySize;
    NSMutableArray* m_textures;             // Array of texture objects
    NSMutableArray* m_texturesUVs;            // Array of (GLfloat*) arrays....each texture may have its own set of UV coordinates.
    NSMutableArray* m_texturesUvsArraysSize;  // For each UV array, we need to know the number of coordinates
    
    //...effect basic info
    DSProgramShader *m_shader;
    
    //...debug data structures
    GLboolean m_showDebugInfo;
    DSProgramShader *m_debugShader;
    GLint m_debugArraySizeInFloats;

    // Selectors for effect draw and debug methods
    SEL m_drawEffectSelector;
    SEL m_drawDebugSelector;

    // Selectors for pipeline modifiers events
    SEL m_onBeforeDrawElementsSelector;
    SEL m_onAfterDrawElementsSelector;
    SEL m_onAfterTexturesEnabledSelector;
    SEL m_onAfterTexturesDisabledSelector;
    SEL m_onAfterLightsEnabledSelector;
    SEL m_onAfterLightsDisabledSelector;
    SEL m_onAfterVerticesEnabledSelector;
    SEL m_onAfterVerticesDisabledSelector;
    SEL m_onAfterNormalsEnabledSelector;
    SEL m_onAfterNormalsDisabledSelector;
    SEL m_onAfterTangentsEnabledSelector;
    SEL m_onAfterTangentsDisabledSelector;
    
    // effect uniforms
    GLfloat m_farPlane;
    GLfloat m_nearPlane;

@public
    //...main effect arrays
    GLuint m_colorsArrayVBO;
    GLfloat* m_colorRGBs;
    GLfloat* m_colorRGBAs;
    
    //...debug arrays
    GLuint m_normalsDebugArrayVBO;
    GLuint m_tangentsDebugArrayVBO;
    GLuint m_binormalDebugArrayVBO;
    GLfloat *m_normalsDebugArray;
    GLfloat *m_tangentsDebugArray;
    GLfloat *m_binormalDebugArray;
}

@property (nonatomic, readwrite) DS_EFFECT_TYPE Type;
@property (nonatomic, readwrite) DS_RENDER_PASS CurrentRenderPass;
@property (nonatomic, readonly) GLint DebugArraySizeInFloats;
@property (nonatomic, readwrite) GLboolean IsCached;
@property (nonatomic, readwrite) GLboolean ShowDebugInfo;
@property (nonatomic, readwrite) GLboolean OverrideRendererCamera;
@property (nonatomic, readwrite) GLuint ColorsArraySize;
@property (nonatomic, strong) NSMutableArray* Textures;
@property (nonatomic, strong) NSMutableArray* TexturesUVs;
@property (nonatomic, strong) NSMutableArray* TexturesUVsArraySize;
@property (nonatomic, strong) DSProgramShader* Shader;
@property (nonatomic, strong) DSProgramShader* UniformColorShader;
@property (nonatomic, readwrite) GLfloat NearPlane;
@property (nonatomic, readwrite) GLfloat FarPlane;
@property (nonatomic, assign) SEL OnBeforeDrawElementsSelector;
@property (nonatomic, assign) SEL OnAfterDrawElementsSelector;
@property (nonatomic, assign) SEL OnAfterTexturesEnabledSelector;
@property (nonatomic, assign) SEL OnAfterTexturesDisabledSelector;
@property (nonatomic, assign) SEL OnAfterLightsEnabledSelector;
@property (nonatomic, assign) SEL OnAfterLightsDisabledSelector;
@property (nonatomic, assign) SEL OnAfterVerticesEnabledSelector;
@property (nonatomic, assign) SEL OnAfterVerticesDisabledSelector;
@property (nonatomic, assign) SEL OnAfterNormalsEnabledSelector;
@property (nonatomic, assign) SEL OnAfterNormalsDisabledSelector;
@property (nonatomic, assign) SEL OnAfterTangentsEnabledSelector;
@property (nonatomic, assign) SEL OnAfterTangentsDisabledSelector;


//...initialization methods
- (id) init;
- (id) initWithEffect:(DSEffect*)sourceEffect;
- (DSEffect*) clone;

// ...maybe we will have to add a reference to the renderer to call the draw function from the renderer to render this objcet.
- (void) drawEffectWithRenderer:(DSRenderer*)renderer;
- (void) initializeShader;
- (void) enableShader;
- (void) enableDebugShader;

//...setters / getters
- (void) addTexture:(DSTexture*)newTexture;
- (void) addTexture:(DSTexture*)newTexture withUVs:(GLfloat*)textureUVs withArraySize:(int)arraySize;
- (void) removeAllTextures;

// ...when the replaceEffectWith message is sent to an entity
// the geometry texture data is updated with details from the effect
- (void) updateFromSpatial:(DSSpatial*)entity;

@end
