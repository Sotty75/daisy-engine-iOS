//
//  DSSurface.h
//  Chapter4
//
//  Created by Luca Paolo Sotgiu on 4/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "DSTypes.h"

@interface DSSurface : NSObject
{
    GLuint vertexBufferSize;
    GLuint indexBufferSize;
        
    @public NSString *m_name;
}

- (GLuint) getVertexBufferSize;
- (GLuint) getIndexBufferSize;
- (GLuint) getTriangleIndexCount;
- (GLvoid) generateVertices:(GLfloat **)vertices withFlag:(GLchar)flags;
- (GLvoid) generateTriangleIndices:(GLushort **)indices;

@end
