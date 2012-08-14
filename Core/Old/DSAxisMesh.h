//
//  DSAxisMesh.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>

@interface DSAxisMesh : NSObject
{
    GLfloat *vertexArray;
    GLfloat *colorArray;
}

- (void) draw;

@end
