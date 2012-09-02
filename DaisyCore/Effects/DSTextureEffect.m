//
//  DSTextureEffect.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSTextureEffect.h"

@implementation DSTextureEffect

- (id) initWithTexture:(DSTexture*)newTexture withUVs:(GLfloat*)textureUVs withArraySize:(int)arraySize
{
    if (self = [super init])
    {
        m_type = DS_EFFECT_TEXTURE;
        
        [m_textures addObject:newTexture];
        [self.TexturesUVsArraySize addObject:[NSNumber numberWithInt:arraySize]];
        
        //...allocate memory to put UVs coordinates for current texture
        GLfloat *destinationArray = (GLfloat*)malloc(arraySize*sizeof(GLfloat));
        memcpy(destinationArray, textureUVs, arraySize*sizeof(GLfloat));
        [self.TexturesUVs addObject:[NSValue valueWithPointer:(void*)destinationArray]];
        
        //...allocate an array for texture VBOs, if exists, add one item
        if (m_textureVBOs == NULL)
            m_textureVBOs = malloc(sizeof(GLuint));
        else
            m_textureVBOs = realloc(m_textureVBOs, [m_textures count]*sizeof(GLuint));
        
        //...set the new VBO value to 0
        m_textureVBOs[[m_textures count]-1] = 0;

    }
    
    return self;
}

@end
