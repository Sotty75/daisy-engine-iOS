//
//  iPhone3DProgrammingTest.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 2/11/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSTypes.h"

typedef struct tag_ConeData
{
    GLfloat coneRadius;
    GLfloat coneHeight;
    GLint coneSlices;
    
    //...vertex and indexes buffers
    GLfloat *coneVertices;
    GLfloat *diskVertices;
    GLubyte *coneIndexes;
    
    //...VBO handlers
    GLuint vertexBuffer;
    GLuint indexBuffer;
    
    //...indices count
    GLuint bodyIndexCount;
    GLuint diskIndexCount;
    
} ConeData;

typedef struct tag_Animation
{
    GLKVector3 currentDirection;
    GLKVector3 newDirection;
    
    GLKQuaternion Start;
    GLKQuaternion End;
    GLKQuaternion Current;

    GLfloat Elapsed;
    GLfloat Duration;
    
} Animation;

typedef struct tag_Chapter_Three
{
    GLfloat rotationAngle;
    GLfloat scale;
    GLKVector2 pivotPoint;
    
} Chapter_Three;

@interface iPhone3DProgrammingTest : NSObject
{
@public
    GLfloat *Chapter_One_Two_Triangles; //...interleaved wiht colors
    ConeData cone;
    Animation animation;
    Chapter_Three chapterThree;
}

- (void) createConeData;

@end
