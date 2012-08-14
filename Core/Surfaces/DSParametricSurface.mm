//
//  DSParametricSurface.m
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/20/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParametricSurface.h"

@implementation DSParametricSurface

- (GLuint) getVertexBufferSize
{
    return vertexBufferSize;
}

- (GLuint) getIndexBufferSize
{
    return indexBufferSize;
}

- (GLint) getVertexCount
{
    return divisions.x * divisions.y;
}

- (GLint) getLineIndexCount
{
    return 4 * slices.x * slices.y;
}

- (GLint) getTriangleIndexCount
{
    return 6 * slices.x * slices.y;
}

- (GLvoid) generateVertices:(GLfloat **)vertices withFlag:(GLchar)flags
{
    GLint floatsPerVertex = 3;
    
    if (flags & VertexFlagsNormals)
        floatsPerVertex += 3;
    
    if (flags & VertexFlagsTexCoords)
        floatsPerVertex += 2;
    
    
    *vertices = (GLfloat *)malloc([self getVertexCount]*floatsPerVertex*sizeof(GLfloat));    
    vertexBufferSize = [self getVertexCount]*floatsPerVertex;
    
    //...use the iterator to address the proper array element while generating the input data
    GLint iterator = 0;

    for (GLint j = 0; j < divisions.y; j++) 
    {
        for (GLint i = 0; i < divisions.x; i++) 
        {
            // Compute Position
            GLKVector2 domain = [self computeDomainFromComponent:i andComponent:j];
            GLKVector3 range = [self evaluate:domain];
            
            // Range value is copied in the vertices array, on the position returned by attribute
            (*vertices)[iterator++] = range.x;
            (*vertices)[iterator++] = range.y;
            (*vertices)[iterator++] = range.z;
            
            // Compute Normal
            if (flags & VertexFlagsNormals) 
            {
                GLfloat s = i, t = j;
                
                // Nudge the point if the normal is indeterminate.
                if (i == 0) s += 0.01f;
                if (i == divisions.x - 1) s -= 0.01f;
                if (j == 0) t += 0.01f;
                if (j == divisions.y - 1) t -= 0.01f;
                
                // Compute the tangents and their cross product.
                GLKVector3 p = [self evaluate:[self computeDomainFromComponent:s andComponent:t]];
                GLKVector3 u = GLKVector3Subtract([self evaluate:[self computeDomainFromComponent:(s + 0.01f) andComponent:t]], p); 
                GLKVector3 v = GLKVector3Subtract([self evaluate:[self computeDomainFromComponent:s andComponent:(t + 0.01f)]], p);
                GLKVector3 normal = GLKVector3Normalize(GLKVector3CrossProduct(u, v));
                if ([self invertNormal:domain])
                    normal = GLKVector3MultiplyScalar(normal, -1);
                
                (*vertices)[iterator++] = normal.x;
                (*vertices)[iterator++] = normal.y;
                (*vertices)[iterator++] = normal.z;
            }
            
            // Compute Texture Coordinates
            if (flags & VertexFlagsTexCoords) 
            {
                GLfloat s = textureCount.x * i / slices.x;
                GLfloat t = textureCount.y * j / slices.y;
                
                (*vertices)[iterator++] = s;
                (*vertices)[iterator++] = t;
            }
        }
    }
}

- (GLvoid) generateLineIndices:(GLushort **)indices
{
    *indices = (GLushort*)malloc([self getLineIndexCount]*sizeof(GLushort));
    indexBufferSize = [self getLineIndexCount];
    
    
    GLint iterator = 0;

    for (GLint j = 0, vertex = 0; j < slices.y; j++) 
    {
        for (GLint i = 0; i < slices.x; i++) 
        {
            GLint next = (i + 1) % (GLint) divisions.x;
            (*indices)[iterator++] = vertex + i;
            (*indices)[iterator++] = vertex + next;
            (*indices)[iterator++] = vertex + i;
            (*indices)[iterator++] = vertex + i + divisions.x;
        }
        vertex += divisions.x;
    }
}

- (GLvoid) generateTriangleIndices:(GLushort **)indices
{
    *indices = (GLushort*)malloc([self getTriangleIndexCount]*sizeof(GLushort));
    indexBufferSize = [self getTriangleIndexCount];
     
    GLint iterator = 0;
    
    for (GLuint j = 0, vertex = 0; j < slices.y; j++) 
    {
        for (GLuint i = 0; i < slices.x; i++) 
        {
            GLushort next = (i + 1) % (GLushort)divisions.x;
            (*indices)[iterator++] = vertex + i;
            (*indices)[iterator++] = vertex + next;
            (*indices)[iterator++] = vertex + i + (GLushort)divisions.x;
            (*indices)[iterator++] = vertex + next;
            (*indices)[iterator++] = vertex + next + (GLushort)divisions.x;
            (*indices)[iterator++] = vertex + i + (GLushort)divisions.x;
        }
        vertex += divisions.x;
    }
}

- (GLvoid) setInterval:(ParametricInterval)interval
{
    divisions = interval.divisions;
    upperBound = interval.upperBound;
    textureCount = interval.textureCount;
    slices = GLKVector2Subtract(divisions, GLKVector2Make(1, 1));
}

- (GLKVector3) evaluate:(GLKVector2)domain
{
    return GLKVector3Make(0, 0, 0);
}

- (GLboolean) invertNormal:(GLKVector2)domain
{
    return false;
}

- (GLKVector2) computeDomainFromComponent:(GLfloat)x andComponent:(GLfloat)y
{
    return GLKVector2Make(x * upperBound.x / slices.x, y * upperBound.y / slices.y);
}

@end
