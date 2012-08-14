//
//  DSParametricSurface.h
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/20/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSTypes.h"
#import "DSSurface.h"



typedef struct tag_ParametricInterval
{
    GLKVector2 divisions;
    GLKVector2 upperBound;
    GLKVector2 textureCount;    
} 
ParametricInterval;

@interface DSParametricSurface : DSSurface
{
    
    GLKVector2 slices;
    GLKVector2 divisions;
    GLKVector2 upperBound;
	GLKVector2 textureCount;
}

- (GLuint) getVertexBufferSize;
- (GLuint) getIndexBufferSize;
- (GLint) getVertexCount;
- (GLint) getLineIndexCount;
- (GLint) getTriangleIndexCount;
- (GLvoid) generateVertices:(GLfloat **)vertices withFlag:(GLchar)flags;
- (GLvoid) generateLineIndices:(GLushort **)indices;
- (GLvoid) generateTriangleIndices:(GLushort **)indices;
- (GLvoid) setInterval:(ParametricInterval)interval;
- (GLKVector3) evaluate:(GLKVector2)domain;
- (GLboolean) invertNormal:(GLKVector2)domain;
- (GLKVector2) computeDomainFromComponent:(GLfloat)i andComponent:(GLfloat)j;


@end
