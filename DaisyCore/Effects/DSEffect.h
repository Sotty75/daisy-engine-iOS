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
    DS_EFFECT_QUANTITY,
    DS_EFFECT_UNKNOWN
}
DS_EFFECT_TYPE;

@interface DSEffect : DSObject
{
    DS_EFFECT_TYPE m_type;
    GLboolean m_isCached;
    GLuint m_colorsArraySize;
    NSMutableArray* m_textures;             // Array of texture objects
    NSMutableArray* m_texturesUVs;            // Array of (GLfloat*) arrays....each texture may have its own set of UV coordinates.
    NSMutableArray* m_texturesUvsArraysSize;  // For each UV array, we need to know the number of coordinates
    
    DSProgramShader *m_shader;
    SEL m_drawEffectSelector;
    
    //...debug data structures
    GLboolean m_showDebugInfo;
    DSProgramShader *m_uniformColorShader;
    GLint m_debugArraySizeInFloats;
    SEL m_drawDebugSelector;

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
@property (nonatomic, readwrite) GLboolean IsCached;
@property (nonatomic, readwrite) GLboolean ShowDebugInfo;
@property (nonatomic, readwrite) GLuint ColorsArraySize;
@property (nonatomic, retain) NSMutableArray* Textures;
@property (nonatomic, retain) NSMutableArray* TexturesUVs;
@property (nonatomic, retain) NSMutableArray* TexturesUVsArraySize;
@property (nonatomic, readonly) GLint DebugArraySizeInFloats;
@property (nonatomic, retain) DSProgramShader* Shader;
@property (nonatomic, retain) DSProgramShader* UniformColorShader;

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
- (void) addTexture:(DSTexture*)newTexture withUVs:(GLfloat*)textureUVs withArraySize:(int)arraySize;

// ...when the setEffect message is sent to an entity
// the geometry texture data is updated with details from the effect
- (void) updateFromSpatial:(DSSpatial*)entity;

@end
