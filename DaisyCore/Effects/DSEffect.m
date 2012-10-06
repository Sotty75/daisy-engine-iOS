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

@synthesize ColorsArraySize = m_colorsArraySize;
@synthesize Textures = m_textures;
@synthesize TexturesUVs = m_texturesUVs;
@synthesize TexturesUVsArraySize = m_texturesUvsArraysSize;
@synthesize IsCached = m_isCached;
@synthesize Shader = m_shader;

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_UNKNOWN;
        
        m_isCached = NO;
        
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
    }
    
    return self;
}

- (id) initWithEffect:(DSEffect*)sourceEffect
{
    if (self = [super init])
    {
        self.IsReady = sourceEffect.IsReady;
        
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
    }

    return self;
}

// Create a clone of the effect, which shares the same colors and textures of the 
// original effect
- (DSEffect*) clone
{
    DSEffect *newEffect = [[[DSEffect alloc] init] autorelease];
    
    newEffect.Type = self.Type;
    newEffect.IsReady = self.IsReady;
    
    //...clone color information
    newEffect->m_colorRGBAs = self->m_colorRGBs;
    newEffect->m_colorRGBs = self->m_colorRGBAs;
    newEffect->m_colorsArraySize = self->m_colorsArraySize;
    newEffect->m_colorsArrayVBO = self->m_colorsArrayVBO;
        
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
    
    [super dealloc];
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

- (void) updateFromSpatial:(DSSpatial*)entity { return; }

#pragma mark -
#pragma mark Rendering Methods
- (void) drawEffectWithRenderer:(DSRenderer*)renderer
{
    [renderer performSelector:m_drawEffectSelector];
    return;
}

#pragma mark -
#pragma mark Setup Effect Shader Methods
- (void) enableShader
{
    if (m_shader != nil)
        [m_shader enable];
}

- (void) initializeShader
{
    return;
}

@end
