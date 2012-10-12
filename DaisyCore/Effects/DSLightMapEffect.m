//
//  DSDarkMapEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/11/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSLightMapEffect.h"

@implementation DSLightMapEffect

- (id) init
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_LIGHT_MAP;
        m_drawEffectSelector = @selector(drawLightMap);
    }
    
    return self;
}

- (id) initWithPrimaryImage:(NSString*)primary withUVs:(GLfloat*)primaryUVs
         withSecondaryImage:(NSString*)lightMap withNormalUVs:(GLfloat*)lightMapUVs
              withArraySize:(int)arraySize usingFormat:(DS_TEXTURE_FILE_FORMAT)fileFormat;
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_LIGHT_MAP;
        m_drawEffectSelector = @selector(drawLightMap);
                
        DSTexture* primaryTexture = [[DSTexture alloc] initWithImage:primary usingFormat:fileFormat];
        primaryTexture.Apply = DS_TAM_REPLACE;
        primaryTexture.Filter = DS_TF_LINEAR;
        primaryTexture.Mipmap = DS_TMM_LINEAR;

        DSTexture* lightMapTexture = [[DSTexture alloc] initWithImage:lightMap usingFormat:fileFormat];
        lightMapTexture.Apply = DS_TAM_MODULATE;
        lightMapTexture.Filter = DS_TF_LINEAR;
        lightMapTexture.Mipmap = DS_TMM_LINEAR;
        
        // store texture objects in the m_textures array
        [m_textures addObject:primaryTexture];
        [m_textures addObject:lightMapTexture];
        
        // set array size for texture UVs
        [self.TexturesUVsArraySize addObject:[NSNumber numberWithInt:arraySize]];
        [self.TexturesUVsArraySize addObject:[NSNumber numberWithInt:arraySize]];
        
        //...allocate memory to put UVs coordinates for current texture
        GLfloat *primaryArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
        GLfloat *lightMapArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
        
        memcpy(primaryArray, primaryUVs, arraySize*sizeof(GLfloat));
        memcpy(lightMapArray, lightMapUVs, arraySize*sizeof(GLfloat));
        
        //...store pointers to both the UVs arrays in the texture pointers collection
        [self.TexturesUVs addObject:[NSValue valueWithPointer:(void*)primaryArray]];
        [self.TexturesUVs addObject:[NSValue valueWithPointer:(void*)lightMapArray]];
    }
    
    return self;
}

- (void) initializeShader
{
    //...we need this call to eventually enable debug mode
    [super initializeShader];
    
    //...initialize the shader program of the effect
    m_shader = [[DSLightMapShader alloc] init];
    
    return;
}


- (void) dealloc
{
    [super dealloc];
}

- (DSEffect*) clone
{
    DSLightMapEffect *newEffect = (DSLightMapEffect*)[super clone];
    return newEffect;
}

@end
