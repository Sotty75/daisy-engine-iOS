//
//  DSVertexColorEffect.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSEffect.h"

@interface DSQuadEffect : DSEffect
{}

- (id) initWithTexture:(DSTexture*)newTexture withUVs:(GLfloat*)textureUVs withArraySize:(int)arraySize;

@end
