//
//  DSVertexColorEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSQuadEffect.h"

@implementation DSQuadEffect

- (id) initWithTexture:(DSTexture*)newTexture withUVs:(GLfloat*)textureUVs withArraySize:(int)arraySize
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_TEXTURE;
        m_drawEffectSelector = @selector(drawQuad);
        
        //...store DSTexture object in the effect texture unit 0
        [m_textures addObject:newTexture];
        
        //...store texture array size in the effect texture unit 0
        [self.TexturesUVsArraySize addObject:[NSNumber numberWithInt:arraySize]];
        
        //...store texture UV array in the effect texture unit 0
        m_destinationArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
        memcpy(m_destinationArray, textureUVs, arraySize*sizeof(GLfloat));
        [self.TexturesUVs addObject:[NSValue valueWithPointer:(void*)m_destinationArray]];
    }
    
    return self;
}

- (void) dealloc
{
    if (m_destinationArray != NULL)
        free(m_destinationArray);
    
    [m_shader release];
    [super dealloc];
}

- (void) initializeShader
{
    //...initialize the shader program of the effect
    m_shader = [[DSQuadShader alloc] init];
    
    return;
}


@end
