//
//  DSTextureEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSTextureEffect.h"
#import "DSOpenGLES2Renderer+effects3d.h"

@implementation DSTextureEffect

- (id) initWithTexture:(DSTexture*)newTexture withUVs:(GLfloat*)textureUVs withArraySize:(int)arraySize
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_TEXTURE;
        m_drawEffectSelector = @selector(drawPixelLighting);
   
        //...store DSTexture object in the effect texture unit 0
        [m_textures addObject:newTexture];
        
        //...store texture array size in the effect texture unit 0
        [self.TexturesUVsArraySize addObject:[NSNumber numberWithInt:arraySize]];
        
        //...store texture UV array in the effect texture unit 0
        GLfloat *destinationArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
        memcpy(destinationArray, textureUVs, arraySize*sizeof(GLfloat));
        [self.TexturesUVs addObject:[NSValue valueWithPointer:(void*)destinationArray]];
    }
    
    return self;
}

- (void) dealloc
{
    [m_shader release];
    [super dealloc];
}

- (void) initializeShader
{
    //...initialize the shader program of the effect
    m_shader = [DSPixelLightingShader getInstance];

    return;
}


@end
