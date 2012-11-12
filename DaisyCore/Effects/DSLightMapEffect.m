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
         withSecondaryImage:(NSString*)darkMap withMapUVs:(GLfloat*)lightMapUVs
              withArraySize:(int)arraySize usingFormat:(DS_TEXTURE_FILE_FORMAT)fileFormat;
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_LIGHT_MAP;
        m_drawEffectSelector = @selector(drawLightMap);
        
        DSTexture* primaryTexture = [[DSTexture alloc] initWithImage:primary usingFormat:fileFormat];
        DSTexture* lightMapTexture = [[DSTexture alloc] initWithImage:darkMap usingFormat:fileFormat];
        
        // store texture objects in the m_textures array
        [m_textures addObject:primaryTexture];
        [m_textures addObject:lightMapTexture];
        
        //...allocate memory to put UVs coordinates for current texture
        m_primaryArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
        m_lightMapArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
        
        memcpy(m_primaryArray, primaryUVs, arraySize*sizeof(GLfloat));
        memcpy(m_lightMapArray, lightMapUVs, arraySize*sizeof(GLfloat));
        
        //...store pointers to both the UVs arrays in the texture pointers collection
        [self.TexturesUVs addObject:[NSValue valueWithPointer:(void*)m_primaryArray]];
        [self.TexturesUVs addObject:[NSValue valueWithPointer:(void*)m_lightMapArray]];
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
    if (m_lightMapArray != NULL)
        free(m_lightMapArray);
    
    if (m_primaryArray != NULL)
        free(m_primaryArray);
    
    [super dealloc];
}

- (DSEffect*) clone
{
    DSLightMapEffect *newEffect = (DSLightMapEffect*)[super clone];
    return newEffect;
}

@end
