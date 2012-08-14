//
//  iPhone3DProgrammingTest.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 2/11/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "iPhone3DProgrammingTest.h"
#import <GLKit/GLKit.h>

@implementation iPhone3DProgrammingTest
- (id) init
{
    if (self = [super init])
    {
        GLfloat vertices[] = 
        {
            -0.5, -0.866, 1, 1, 0.5, 1,
            0.5, -0.866, 1, 1, 0.5, 1,
            0, 1, 1, 1, 0.5, 1,
            -0.5, -0.866, 0.5, 0.5, 0.5, 1,
            0.5, -0.866, 0.5, 0.5, 0.5, 1,
            0, -0.4, 0.5, 0.5, 0.5, 1,
        };
        
        Chapter_One_Two_Triangles = (GLfloat*)malloc(36 * sizeof(GLfloat));
        memcpy(Chapter_One_Two_Triangles, vertices, 36 * sizeof(GLfloat));
        
        [self createConeData];
    }
    
    return self;
}

- (void) createConeData
{
    /********************************* CHAPTER TWO - BEGIN *********************************/
//    cone.coneRadius = 0.5f;
//    cone.coneHeight = 1.866f;
//    cone.coneSlices = 40;
//    
//    int numberOfVertices = (cone.coneSlices + 1) * 2;
//    //...generate vertices for cone (number of slices + 1) * 2 is the number of vertices
//    //...7 * sizeof(GLfloat) is the number of bytes encompassing 
//    //...3 cordinates per vertex and 4 color components per vertex
//    cone.coneVertices = malloc(numberOfVertices*7*sizeof(GLfloat));
//    GLfloat dtheta = 2*PI / cone.coneSlices;
//    GLfloat theta = 0;
//    
//    for (int i = 0; i < numberOfVertices/2; ++i)
//    {
//        float brightness = sin(theta);
//        
//        if (brightness < 0)
//            brightness = -brightness;
//        
//        NSLog(@"theta: %f", theta);
//        NSLog(@"sin(theta): %f", sin(theta));        
//        NSLog(@"Brighness: %f", brightness);
//        
//        // Apex Vertex
//        cone.coneVertices[14*i + 0] = 0;
//        cone.coneVertices[14*i + 1] = 1;
//        cone.coneVertices[14*i + 2] = 0;
//        
//        // Greyscale gradient
//        cone.coneVertices[14*i + 3] = brightness;
//        cone.coneVertices[14*i + 4] = brightness;
//        cone.coneVertices[14*i + 5] = brightness;
//        cone.coneVertices[14*i + 6] = brightness;
//        
//        // Rim Vertex
//        cone.coneVertices[14*i + 7] = cone.coneRadius * cos(theta);
//        cone.coneVertices[14*i + 8] = 1 - cone.coneHeight;
//        cone.coneVertices[14*i + 9] = cone.coneRadius * sin(theta);
//        cone.coneVertices[14*i + 10] = brightness;
//        cone.coneVertices[14*i + 11] = brightness;
//        cone.coneVertices[14*i + 12] = brightness;
//        cone.coneVertices[14*i + 13] = brightness;
//        
//        theta += dtheta;
//    }
//    
//    
//    //...generate vertices for the disk
//    numberOfVertices = cone.coneSlices + 2;
//    cone.diskVertices = malloc(7*numberOfVertices*sizeof(GLfloat));
//    
//    //...initialize the center vertex of the triangle fan
//    cone.diskVertices[0] = 0;
//    cone.diskVertices[1] = 1 - cone.coneHeight;
//    cone.diskVertices[2] = 0;
//    cone.diskVertices[3] = 0.75;
//    cone.diskVertices[4] = 0.75;
//    cone.diskVertices[5] = 0.75;
//    cone.diskVertices[6] = 1;
//    
//    theta = 0;
//    
//    for (int i = 0; i < numberOfVertices; ++i)
//    {   
//        cone.diskVertices[7*i+0] = cone.coneRadius * cos(theta);
//        cone.diskVertices[7*i+1] = 1 - cone.coneHeight;
//        cone.diskVertices[7*i+2] = cone.coneRadius * sin(theta);
//        cone.diskVertices[7*i+3] = 0.75;
//        cone.diskVertices[7*i+4] = 0.75;
//        cone.diskVertices[7*i+5] = 0.75;
//        cone.diskVertices[7*i+6] = 1;
//        
//        theta += dtheta;
//    }    
    /********************************* CHAPTER TWO - END *********************************/
    
    /********************************* CHAPTER THREE - BEGIN *********************************/
    chapterThree.rotationAngle = 0;
    chapterThree.scale = 1;
    chapterThree.pivotPoint = GLKVector2Make(1, 0);
    
    cone.coneRadius = 0.5f;
    cone.coneHeight = 1.866f;
    cone.coneSlices = 60;


    GLfloat dtheta = 2*PI / cone.coneSlices;
    int vertexCount = cone.coneSlices * 2 + 1;
    cone.coneVertices = (GLfloat*)malloc(vertexCount*7*sizeof(GLfloat)); 

    
    // Cone's body
    GLfloat theta = 0;
    int k = 0;
    for (int j = 0; j < (vertexCount-1)/2; ++j)
    {
        float brightness = sin(theta);
        
        if (brightness < 0)
            brightness = -brightness;
        
        NSLog(@"theta: %f", theta);
        NSLog(@"sin(theta): %f", sin(theta));        
        NSLog(@"Brighness: %f", brightness);
        
        // Apex Vertex
        cone.coneVertices[k++] = 0;
        cone.coneVertices[k++] = 1;
        cone.coneVertices[k++] = 0;
        
        // Greyscale gradient
        cone.coneVertices[k++] = brightness;
        cone.coneVertices[k++] = brightness;
        cone.coneVertices[k++] = brightness;
        cone.coneVertices[k++] = brightness;
        
        // Rim Vertex
        cone.coneVertices[k++] = cone.coneRadius * cos(theta);
        cone.coneVertices[k++] = 1 - cone.coneHeight;
        cone.coneVertices[k++] = cone.coneRadius * sin(theta);
        cone.coneVertices[k++] = brightness;
        cone.coneVertices[k++] = brightness;
        cone.coneVertices[k++] = brightness;
        cone.coneVertices[k++] = brightness;
        
        theta += dtheta;
    }
    
    // Disk Center
    cone.coneVertices[k++] = 0;
    cone.coneVertices[k++] = 1 - cone.coneHeight;
    cone.coneVertices[k++] = 0;
    cone.coneVertices[k++] = 1;
    cone.coneVertices[k++] = 1;
    cone.coneVertices[k++] = 1;
    cone.coneVertices[k++] = 1;
    
    // Index Generation
    cone.bodyIndexCount = cone.coneSlices * 3;
    cone.diskIndexCount = cone.coneSlices * 3;
    cone.coneIndexes = (GLubyte*)malloc((cone.bodyIndexCount + cone.diskIndexCount)*sizeof(GLubyte));
    int i = 0;
    for (int j = 0; j < cone.coneSlices*2; j += 2)
    {
        cone.coneIndexes[i++] = j;
        cone.coneIndexes[i++] = (j + 1) % (2 * cone.coneSlices);
        cone.coneIndexes[i++] = (j + 3) % (2 * cone.coneSlices);
    }
    
    int diskCenterIndex = vertexCount - 1;
    for (int j = 1; j < cone.coneSlices*2+1; j += 2)
    {
        cone.coneIndexes[i++] = diskCenterIndex;
        cone.coneIndexes[i++] = j;
        cone.coneIndexes[i++] = (j + 2) % (2 * cone.coneSlices);
    }
    
    //...once the array have been created, we create the buffer objects
    glGenBuffers(1, &cone.vertexBuffer);
    glGenBuffers(1, &cone.indexBuffer);
    
    //...we bind the buffer objects to a specific target data
    glBindBuffer(GL_ARRAY_BUFFER, cone.vertexBuffer);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, cone.indexBuffer);
    
    //...we fill the VBO with the actual data
    glBufferData(GL_ARRAY_BUFFER, vertexCount * 7 * sizeof(GLfloat), cone.coneVertices, GL_STATIC_DRAW);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, (cone.bodyIndexCount + cone.diskIndexCount)*sizeof(GLubyte), cone.coneIndexes, GL_STATIC_DRAW);
    
    /********************************* CHAPTER THREE - END *********************************/
}

- (void) dealloc
{
    free(Chapter_One_Two_Triangles);
    
    [super dealloc];
}

@end
