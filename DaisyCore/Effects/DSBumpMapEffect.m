//
//  DSBumpMapEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBumpMapEffect.h"

@implementation DSBumpMapEffect

@synthesize Light = m_light;

- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_BUMP_MAPPING;
        m_drawEffectSelector = @selector(drawBumpMap);
    }
    
    return self;
}

- (id) initWithPrimaryImage:(NSString*)primaryFileName withUVs:(GLfloat*)primaryUVs
              withNormalMap:(NSString*)normalMapFileName withNormalUVs:(GLfloat*)normalUVs
              withArraySize:(int)arraySize usingFormat:(DS_TEXTURE_FILE_FORMAT)fileFormat
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_BUMP_MAPPING;        
        m_drawEffectSelector = @selector(drawBumpMap);

        // initiaize the colors array used to store the tangent space lights.
        // we can infer it from the number of UV coordinates, color values will be twice as
        m_colorsArraySize =  2 * arraySize;
        m_colorRGBAs = (GLfloat*)malloc(m_colorsArraySize * sizeof(GLfloat));
        
        for (int i = 0; i < m_colorsArraySize; ++i)
            m_colorRGBAs[i] = 1.0;
        
        DSTexture* normalMap = [[DSTexture alloc] initWithImage:normalMapFileName usingFormat:fileFormat];
        normalMap.Apply = DS_TAM_COMBINE;
        normalMap.Filter = DS_TF_LINEAR;
        normalMap.Mipmap = DS_TMM_LINEAR;
        normalMap.CombineFuncRGB = DS_TACF_DOT3_RGBA;
        normalMap.CombineFuncAlpha = DS_TACF_MODULATE;
        normalMap.CombineSrc0_RGB = DS_TACS_TEXTURE;
        normalMap.CombineOp0_RGB = DS_TACO_SRC_COLOR;
        normalMap.CombineSrc1_RGB = DS_TACS_PRIMARY_COLOR;
        normalMap.CombineOp1_RGB = DS_TACO_SRC_COLOR;
        
        DSTexture* primary = [[DSTexture alloc] initWithImage:primaryFileName usingFormat:fileFormat];
        primary.Apply = DS_TAM_REPLACE;
        
        // store texture objects in the m_textures array
        [m_textures addObject:normalMap];
        [m_textures addObject:primary];
        
        // set array size for texture UVs
        [self.TexturesUVsArraySize addObject:[NSNumber numberWithInt:arraySize]];
        [self.TexturesUVsArraySize addObject:[NSNumber numberWithInt:arraySize]];
        
        //...allocate memory to put UVs coordinates for current texture
        GLfloat *primaryArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
        GLfloat *normalMapArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
        
        memcpy(primaryArray, primaryUVs, arraySize*sizeof(GLfloat));
        memcpy(normalMapArray, normalUVs, arraySize*sizeof(GLfloat));
        
        //...store pointers to both the UVs arrays in the texture pointers collection
        [self.TexturesUVs addObject:[NSValue valueWithPointer:(void*)normalMapArray]];
        [self.TexturesUVs addObject:[NSValue valueWithPointer:(void*)primaryArray]];
        
        //...allocate an array for texture VBOs, if exists, add one item
        if (m_textureVBOs == NULL)
            m_textureVBOs = malloc(2*sizeof(GLuint));
        else
        {
            free(m_textureVBOs);
            m_textureVBOs = malloc(2*sizeof(GLuint));
        }
        
        //...set the new VBO value to 0
        m_textureVBOs[0] = 0;
        m_textureVBOs[1] = 0;
    }
    
    return self;
}


- (void) dealloc
{
    [m_light release];
    [super dealloc];
}

- (DSEffect*) clone
{
    DSBumpMapEffect *newEffect = (DSBumpMapEffect*)[super clone];
    
    if (m_light != nil)
    {
        [m_light retain];
        [newEffect->m_light release];
        newEffect->m_light = m_light;
    }
    
    
    return newEffect;
}

@end
