//
//  Chapter6Scene.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "Chapter6Scene.h"

@implementation Chapter6Scene 

- (void) render
{
    // [knot render];
    
}

- (DSSpatial *) getRootNode
{
    return (DSSpatial*)dado;
}

- (id) init
{
    if (self = [super init]) 
    {
        
        // DSMeshReader *reader = [[DSMeshReader alloc] init];
        // DSMeshSurface *mesh = [reader CreateMeshFromObj:@"dado" withDrawElements:YES];
        // meshGeometry = [[DSGeometry alloc] init];
        // [meshGeometry createFromMesh:mesh];

        // DSParametricTrefoilKnot *knotSurface =[ [DSParametricTrefoilKnot alloc] initWithScale:1.6f];
        // knot = [[DSGeometry alloc] init];
        // [knot createFromSurface:knotSurface withTexture:@"Grid16"];
        // [knotSurface release];
        // [reader release];
        
        // meshGeometry_new = [[DSGeometry_New alloc] init];
        
        dado = [[DSTriMesh alloc] initWithObjFile:@"dado"];
        
    }

    return self;
}

- (void) dealloc
{
    [dado release];
    [knot release];
    [super dealloc];
}
@end
