//
//  DSParticles.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSParticles.h"

@implementation DSParticles

- (id) initWithLocations:(GLKVector3*)locations withSizes:(GLfloat*)sizes wantNormalsFlag:(BOOL)wantNormals
{
    if (self = [super init]) {
        ;
    }
    
    return self;
}

- (void) setActiveQuantity:(GLuint)activeQuantity
{}

- (GLuint) getActiveQuantity
{
    return 0;
}

- (void) generateParticles
{}

@end
