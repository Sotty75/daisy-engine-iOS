//
//  DSParticles.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSTriMesh.h"

@interface DSParticles : DSTriMesh
{
    GLKVector3* m_locations;
    GLfloat* m_sizes;
    GLfloat m_sizeAdjust;
    GLuint m_activeQuantity;
}

- (id) initWithLocations:(GLKVector3*)locations withSizes:(GLfloat*)sizes wantNormalsFlag:(BOOL)wantNormals;
- (void) setActiveQuantity:(GLuint)activeQuantity;
- (GLuint) getActiveQuantity;
- (void) generateParticles;

@end
