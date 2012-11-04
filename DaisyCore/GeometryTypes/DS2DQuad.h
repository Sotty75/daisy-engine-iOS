//
//  DSQuad.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGeometry_New.h"
#import "DSQuadEffect.h"

@interface DS2DQuad : DSGeometry_New
{
}

- (id) initWithTexture:(DSTexture*)texture origin:(CGPoint)origin width:(GLuint)w height:(GLuint)h;
@end
