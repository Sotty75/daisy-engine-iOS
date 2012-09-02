//
//  DSVertexColorEffect.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSEffect.h"

@interface DSVertexColorEffect : DSEffect

- (id)initWithRGBsColorArray:(GLfloat*)RGBsColorArray ofSize:(GLuint)size;
- (id)initWithRGBAsColorArray:(GLfloat*)RGBAsColorArray ofSize:(GLuint)size;

@end
