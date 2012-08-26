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

@interface DSEffect : DSObject
{
    GLuint m_colorsArraySize;
    NSMutableArray* m_textures;               // Array of texture objects
    NSMutableArray* m_texturesUVs;            // Array of (GLfloat*) arrays....each texture may have its own set of UV coordinates.
    NSMutableArray* m_texturesUvsArraysSize;  // For each UV array, we need to know the number of coordinates
                                              // (required for cloning by memcpy)
    SEL m_drawEffectSelector;

@public
    GLuint m_colorsArrayVBO;
    GLuint* m_textureVBOs;
    GLfloat* m_colorRGBs;
    GLfloat* m_colorRGBAs;
}

@property (nonatomic, readwrite) GLuint ColorsArraySize;
@property (nonatomic, retain) NSMutableArray* Textures;
@property (nonatomic, retain) NSMutableArray* TexturesUVs;
@property (nonatomic, retain) NSMutableArray* TexturesUVsArraySize;

- (id) init;
- (id) initWithEffect:(DSEffect*)sourceEffect;

// ...maybe we will have to add a reference to the renderer to call the draw function from the renderer to render this objcet.
- (void) drawWithRenderer:(DSRenderer*)renderer;
- (void) drawEffectUsingRenderer:(DSRenderer*)renderer;
- (DSEffect*) clone;

- (void) addTexture:(DSTexture*)newTexture;
- (void) addTexture:(DSTexture*)newTexture withUVs:(GLfloat*)textureUVs withArraySize:(int)arraySize;


@end
