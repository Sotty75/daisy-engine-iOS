//
//  DSEffect.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/23/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSEffect.h"
#import "DSTriMesh.h"

@implementation DSEffect

@synthesize Type = m_type;
@synthesize CurrentRenderPass = m_currentRenderPass;
@synthesize ColorsArraySize = m_colorsArraySize;
@synthesize Textures = m_textures;
@synthesize TexturesUVs = m_texturesUVs;
@synthesize TexturesUVsArraySize = m_texturesUvsArraysSize;
@synthesize IsCached = m_isCached;
@synthesize Shader = m_shader;
@synthesize ShowDebugInfo = m_showDebugInfo;
@synthesize DebugArraySizeInFloats = m_debugArraySizeInFloats;
@synthesize UniformColorShader = m_debugShader;
@synthesize NearPlane = m_nearPlane;
@synthesize FarPlane = m_farPlane;
@synthesize OnBeforeDrawElementsSelector = m_onBeforeDrawElementsSelector;
@synthesize OnAfterDrawElementsSelector = m_onAfterDrawElementsSelector;
@synthesize OnAfterTexturesEnabledSelector = m_onAfterTexturesEnabledSelector;
@synthesize OnAfterTexturesDisabledSelector = m_onAfterTexturesDisabledSelector;
@synthesize OnAfterLightsEnabledSelector = m_onAfterLightsEnabledSelector;
@synthesize OnAfterLightsDisabledSelector = m_onAfterLightsDisabledSelector;
@synthesize OnAfterVerticesEnabledSelector = m_onAfterVerticesEnabledSelector;
@synthesize OnAfterVerticesDisabledSelector = m_onAfterVerticesDisabledSelector;
@synthesize OnAfterNormalsEnabledSelector = m_onAfterNormalsEnabledSelector;
@synthesize OnAfterNormalsDisabledSelector = m_onAfterNormalsDisabledSelector;
@synthesize OnAfterTangentsEnabledSelector = m_onAfterTangentsEnabledSelector;
@synthesize OnAfterTangentsDisabledSelector = m_onAfterTangentsDisabledSelector;

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_UNKNOWN;
        m_currentRenderPass = DS_RENDER_PASS_UNKNOWN;
        m_isCached = NO;
        m_showDebugInfo = NO;
        
        //...initialize the colors array structures
        m_colorRGBAs = NULL;
        m_colorRGBs = NULL;
        m_colorsArraySize = 0;
        
        //...initialize the textures attached to this node
        m_textures = [[NSMutableArray alloc] init];
        m_texturesUVs = [[NSMutableArray alloc] init];
        m_texturesUvsArraysSize = [[NSMutableArray alloc] init];
        
        //...if using OpenGL ES 2.0 initialize the effect shader
        DSGlobalSettings* settings = [DSGlobalSettings getInstance];
        if (!settings.ForceES1)
            [self initializeShader];
        
        //...define the draw effect selector (a method in the renderer class)
        m_drawEffectSelector = @selector(drawPrimitive);
        m_drawDebugSelector = @selector(drawDebugInfo);
    
        //...initialize the selectors for on after events to NULL
        m_onBeforeDrawElementsSelector = NULL;
        m_onAfterDrawElementsSelector = NULL;
        m_onAfterTexturesEnabledSelector = NULL;
        m_onAfterTexturesDisabledSelector = NULL;
        m_onAfterLightsDisabledSelector = NULL;
        m_onAfterLightsEnabledSelector = NULL;
        m_onAfterVerticesEnabledSelector = NULL;
        m_onAfterVerticesDisabledSelector = NULL;
        m_onAfterNormalsEnabledSelector = NULL;
        m_onAfterNormalsDisabledSelector = NULL;
        m_onAfterTangentsEnabledSelector = NULL;
        m_onAfterTangentsDisabledSelector = NULL;
        
        //...shader uniforms value
        m_nearPlane = 0;
        m_farPlane = 0;
    }
    
    return self;
}

- (id) initWithEffect:(DSEffect*)sourceEffect
{
    if (self = [super init])
    {
        
        //...if using OpenGL ES 2.0 initialize the effect shader
        DSGlobalSettings* settings = [DSGlobalSettings getInstance];
        if (!settings.ForceES1)
            [self initializeShader];
        
        //...generic effect properties
        m_type = sourceEffect->m_type;
        m_currentRenderPass = sourceEffect->m_currentRenderPass;
        m_isCached = NO;
        m_showDebugInfo = sourceEffect->m_showDebugInfo;
        m_drawEffectSelector = sourceEffect->m_drawEffectSelector;
        m_drawDebugSelector = sourceEffect->m_drawDebugSelector;
        
        /////////////////////////////////////////////////
        //...copy colors information from source effect
        /////////////////////////////////////////////////
        if (sourceEffect->m_colorRGBAs != NULL)
        {
            m_colorRGBs = NULL;
            m_colorsArraySize = sourceEffect.ColorsArraySize;
            m_colorRGBAs = (GLfloat*)malloc(m_colorsArraySize * sizeof(GLfloat));
            memcpy(m_colorRGBAs, sourceEffect->m_colorRGBAs, m_colorsArraySize * sizeof(GLfloat));
        }
        else if (sourceEffect->m_colorRGBs != NULL)
        {
            m_colorRGBAs = NULL;
            m_colorsArraySize = sourceEffect.ColorsArraySize;
            m_colorRGBs = (GLfloat*)malloc(m_colorsArraySize * sizeof(GLfloat));
            memcpy(m_colorRGBs, sourceEffect->m_colorRGBs, m_colorsArraySize * sizeof(GLfloat));
        }
        else
        {
            m_colorsArraySize = 0;
            m_colorRGBs = NULL;
            m_colorRGBAs = NULL;
        }
        
        /////////////////////////////////////////////////
        //...copy texture information from source effect
        /////////////////////////////////////////////////
        m_textures = [[NSMutableArray alloc] init];
        for (DSTexture* currentTexture in sourceEffect.Textures)
        {
            [m_textures addObject:currentTexture];
        }
        
        m_texturesUvsArraysSize = [[NSMutableArray alloc] init];
        for (NSNumber* currentNumber in sourceEffect.TexturesUVsArraySize)
        {
            [m_texturesUvsArraysSize addObject:currentNumber];
        }
        
        int currentIndex = 0;
        m_texturesUVs = [[NSMutableArray alloc] init];
        for (NSValue* currentArray in sourceEffect.TexturesUVs)
        {
            //...allocate memory to put UVs coordinates for current texture
            int arraySize = [(NSNumber *)[sourceEffect.TexturesUVsArraySize objectAtIndex:currentIndex] intValue];
            GLfloat *destinationArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
            
            //...get array starting address from source, and clone memory
            NSValue *sourcePointerBoxed = [sourceEffect.TexturesUVs objectAtIndex:currentIndex];
            GLfloat *sourceArray = (GLfloat*)[sourcePointerBoxed pointerValue];
            memcpy(destinationArray, sourceArray, arraySize*sizeof(GLfloat));
            
            //...add the new pointer to the destination array
            [m_texturesUVs addObject:[NSValue valueWithPointer:(void*)destinationArray]];
            
            currentIndex++;
        }

        m_onBeforeDrawElementsSelector = sourceEffect.OnBeforeDrawElementsSelector;
        m_onAfterDrawElementsSelector = sourceEffect.OnAfterDrawElementsSelector;
        m_onAfterTexturesEnabledSelector = sourceEffect.OnAfterTexturesEnabledSelector;
        m_onAfterTexturesDisabledSelector = sourceEffect.OnAfterTexturesDisabledSelector;
        m_onAfterLightsEnabledSelector = sourceEffect.OnAfterLightsEnabledSelector;
        m_onAfterLightsDisabledSelector = sourceEffect.OnAfterLightsDisabledSelector;
        m_onAfterVerticesEnabledSelector = sourceEffect.OnAfterVerticesEnabledSelector;
        m_onAfterVerticesDisabledSelector = sourceEffect.OnAfterVerticesDisabledSelector;
        m_onAfterNormalsEnabledSelector = sourceEffect.OnAfterNormalsEnabledSelector;
        m_onAfterNormalsDisabledSelector = sourceEffect.OnAfterNormalsDisabledSelector;
        m_onAfterTangentsEnabledSelector = sourceEffect.OnAfterTangentsEnabledSelector;
        m_onAfterTangentsDisabledSelector = sourceEffect.OnAfterTangentsDisabledSelector;
        
        //...shader uniforms value
        m_nearPlane = sourceEffect.NearPlane;
        m_farPlane = sourceEffect.FarPlane;

    }

    return self;
}

// Create a clone of the effect, which shares the same colors and textures of the 
// original effect
- (DSEffect*) clone
{
    DSEffect *newEffect = [[[DSEffect alloc] init] autorelease];
    newEffect.Type = self.Type;
    newEffect.CurrentRenderPass = self.CurrentRenderPass;
    newEffect->m_showDebugInfo = m_showDebugInfo;
    newEffect->m_drawEffectSelector = m_drawEffectSelector;
    newEffect->m_drawDebugSelector = m_drawDebugSelector;
    
    //...clone color information
    newEffect->m_colorRGBAs = self->m_colorRGBs;
    newEffect->m_colorRGBs = self->m_colorRGBAs;
    newEffect->m_colorsArraySize = self->m_colorsArraySize;
    newEffect->m_colorsArrayVBO = self->m_colorsArrayVBO;
    
    newEffect.OnBeforeDrawElementsSelector = self.OnBeforeDrawElementsSelector;
    newEffect.OnAfterDrawElementsSelector = self.OnAfterDrawElementsSelector;
    newEffect.OnAfterTexturesEnabledSelector = self.OnAfterTexturesEnabledSelector;
    newEffect.OnAfterTexturesDisabledSelector = self.OnAfterTexturesDisabledSelector;
    newEffect.OnAfterLightsEnabledSelector = self.OnAfterLightsEnabledSelector;
    newEffect.OnAfterLightsDisabledSelector = self.OnAfterLightsDisabledSelector;
    newEffect.OnAfterVerticesEnabledSelector = self.OnAfterVerticesEnabledSelector;
    newEffect.OnAfterVerticesDisabledSelector = self.OnAfterVerticesDisabledSelector;
    newEffect.OnAfterNormalsEnabledSelector = self.OnAfterNormalsEnabledSelector;
    newEffect.OnAfterNormalsDisabledSelector = self.OnAfterNormalsDisabledSelector;
    newEffect.OnAfterTangentsEnabledSelector = self.OnAfterTangentsEnabledSelector;
    newEffect.OnAfterTangentsDisabledSelector = self.OnAfterTangentsDisabledSelector;

    //...shader uniforms value
    newEffect.NearPlane = self.NearPlane;
    newEffect.FarPlane = self.FarPlane;

    // the information stored in NSMutableArray collections
    // is cloned by first releasing the original object (the one created in the init method)
    // then adding a reference to the collection of the originating effect.
    if (m_textures != nil)
    {
        [newEffect->m_textures release];
        [m_textures retain];
        newEffect->m_textures = self->m_textures;
    }
    
    if (m_texturesUVs != nil)
    {
        [newEffect->m_texturesUVs release];
        [m_texturesUVs retain];
        newEffect->m_texturesUVs = self->m_texturesUVs;
    }
    
    if (m_texturesUvsArraysSize != nil)
    {
        [newEffect->m_texturesUvsArraysSize release];
        [m_texturesUvsArraysSize retain];
        newEffect->m_texturesUvsArraysSize = self->m_texturesUvsArraysSize;
    }
    
    
    return newEffect;
}

- (void) dealloc
{
    [m_textures release];
    [m_texturesUvsArraysSize release];
    
    for (NSValue* arrayPointer in m_texturesUVs)
        free((GLfloat*)[arrayPointer pointerValue]);
    
    [m_texturesUVs release];
    
    if (m_colorRGBAs != NULL)
        free(m_colorRGBAs);
    
    if (m_colorRGBs != NULL)
        free(m_colorRGBs);
    
    if (m_normalsDebugArray != NULL)
        free(m_normalsDebugArray);
    
    if (m_tangentsDebugArray != NULL)
        free(m_tangentsDebugArray);
    
    [m_debugShader release];
    
    [super dealloc];
}

// Add a texture which doesn't have UVs defined
// It is useful for example for shadow maps
- (void) addTexture:(DSTexture *)newTexture
{
    [m_textures addObject:newTexture];
    [self.TexturesUVsArraySize addObject:[NSNumber numberWithInt:0]];
    [self.TexturesUVs addObject:[NSValue valueWithPointer:NULL]];
}

- (void) addTexture:(DSTexture*)newTexture withUVs:(GLfloat*)textureUVs withArraySize:(int)arraySize
{    
    [m_textures addObject:newTexture];
    [self.TexturesUVsArraySize addObject:[NSNumber numberWithInt:arraySize]];
    
    //...allocate memory to put UVs coordinates for current texture
    GLfloat *destinationArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
    memcpy(destinationArray, textureUVs, arraySize*sizeof(GLfloat));
    [self.TexturesUVs addObject:[NSValue valueWithPointer:(void*)destinationArray]];
    
    return;
}

- (void) removeAllTextures
{
    [m_textures removeAllObjects];
    [self.TexturesUVsArraySize removeAllObjects];
    
    for (NSValue *uvArray in self.TexturesUVs)
    {
        GLfloat *arrayPointer = (GLfloat*)[uvArray pointerValue];
        free(arrayPointer);
    }
    
    [self.TexturesUVs removeAllObjects];
}

#pragma mark -
#pragma mark Rendering Methods
- (void) drawEffectWithRenderer:(DSRenderer*)renderer
{
    [renderer performSelector:m_drawEffectSelector];
    
    if (m_showDebugInfo)
        [renderer performSelector:m_drawDebugSelector];

    return;
}

#pragma mark -
#pragma mark Setup Effect Shader Methods
- (void) enableShader
{
    if (m_shader != nil)
        [m_shader enable];
}

- (void) enableDebugShader
{
    if (m_debugShader != nil)
        [m_debugShader enable];
}

- (void) initializeShader
{
    return;
}

#pragma mark -
#pragma mark Debug Info Setup
- (void) updateFromSpatial:(DSSpatial *)entity
{
    if (m_showDebugInfo)
    {
        //..alloc program shader for debug rendering
        m_debugShader = [[DSUniformColorShader alloc] init];
        
        // cast spatial to geometry object only if DSTriMesh
        if (![entity isKindOfClass:[DSTriMesh class]])
            return;
        
        DSTriMesh *geometry = (DSTriMesh*)entity;
        
        if (geometry.GeometryFormat == DS_GEOMETRYFORMAT_V3)
            return;
        
        m_debugArraySizeInFloats = geometry.VertexCount * 6;
        
        GLfloat  *sourceArray = geometry->m_interleavedArray;
        GLuint stride = geometry.Stride / sizeof(GLfloat);
    
        if (m_normalsDebugArray != NULL)
        {
            free(m_normalsDebugArray);
        }
    
        m_normalsDebugArray = malloc(m_debugArraySizeInFloats * sizeof(GLfloat));
        // for each vertex, add the corresponding vector (and vector + normal) to the array
        for (int currentElement = 0; currentElement < geometry.VertexCount; currentElement++)
        {
            m_normalsDebugArray[6*currentElement + 0] = sourceArray[stride * currentElement + 0];
            m_normalsDebugArray[6*currentElement + 1] = sourceArray[stride * currentElement + 1];
            m_normalsDebugArray[6*currentElement + 2] = sourceArray[stride * currentElement + 2];
            m_normalsDebugArray[6*currentElement + 3] = sourceArray[stride * currentElement + 0] + sourceArray[stride * currentElement+3] / 10;
            m_normalsDebugArray[6*currentElement + 4] = sourceArray[stride * currentElement + 1] + sourceArray[stride * currentElement+4] / 10;
            m_normalsDebugArray[6*currentElement + 5] = sourceArray[stride * currentElement + 2] + sourceArray[stride * currentElement+5] / 10;
        }
    
    
    
        if (geometry.GeometryFormat > DS_GEOMETRYFORMAT_V3_N3_RGBA4)
        {
            if (m_tangentsDebugArray != NULL)
            {
                free(m_tangentsDebugArray);
            }

            m_tangentsDebugArray = malloc(m_debugArraySizeInFloats * sizeof(GLfloat));
            
            // for each vertex, add the corresponding vector (and vector + normal) to the array
            for (int currentElement = 0; currentElement < geometry.VertexCount; currentElement++)
            {
                m_tangentsDebugArray[6*currentElement + 0] = sourceArray[stride * currentElement + 0];
                m_tangentsDebugArray[6*currentElement + 1] = sourceArray[stride * currentElement + 1];
                m_tangentsDebugArray[6*currentElement + 2] = sourceArray[stride * currentElement + 2];
                m_tangentsDebugArray[6*currentElement + 3] = sourceArray[stride * currentElement + 0] + sourceArray[stride * currentElement+6] / 10;
                m_tangentsDebugArray[6*currentElement + 4] = sourceArray[stride * currentElement + 1] + sourceArray[stride * currentElement+7] / 10;
                m_tangentsDebugArray[6*currentElement + 5] = sourceArray[stride * currentElement + 2] + sourceArray[stride * currentElement+8] / 10;
            }
            
            if (m_binormalDebugArray != NULL)
            {
                free(m_binormalDebugArray);
            }

            m_binormalDebugArray = malloc(m_debugArraySizeInFloats * sizeof(GLfloat));
            for (int currentElement = 0; currentElement < geometry.VertexCount; currentElement++)
            {
                GLKVector3 normal = GLKVector3Make(sourceArray[stride * currentElement+3],
                                                   sourceArray[stride * currentElement+4],
                                                   sourceArray[stride * currentElement+5]);

                GLKVector3 tangent = GLKVector3Make(sourceArray[stride * currentElement+6],
                                                    sourceArray[stride * currentElement+7],
                                                    sourceArray[stride * currentElement+8]);
                
                GLKVector3 binormal = GLKVector3CrossProduct(normal, tangent);
                binormal = GLKVector3MultiplyScalar(binormal, 0.1);
                
                m_binormalDebugArray[6*currentElement + 0] = sourceArray[stride * currentElement + 0];
                m_binormalDebugArray[6*currentElement + 1] = sourceArray[stride * currentElement + 1];
                m_binormalDebugArray[6*currentElement + 2] = sourceArray[stride * currentElement + 2];
                m_binormalDebugArray[6*currentElement + 3] = sourceArray[stride * currentElement + 0] + binormal.x;
                m_binormalDebugArray[6*currentElement + 4] = sourceArray[stride * currentElement + 1] + binormal.y;
                m_binormalDebugArray[6*currentElement + 5] = sourceArray[stride * currentElement + 2] + binormal.z;

            }
        }
    }
}



@end
