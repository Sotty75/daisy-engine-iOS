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
    return (DSSpatial*)root;
}

- (id) init
{
    if (self = [super init]) 
    {
        [self buildScene];
    }

    return self;
}

- (void) buildScene
{
    root = [[DSNode alloc] init];
    light = [[DSLight_New alloc] init];
    dice = [[DSTriMesh alloc] initWithObjFile:@"dado"];
    
    [root attachChild:dice];
    [root setLight:light];
}

- (void) destroyScene
{
    
}

- (void) releaseScene
{
    [dice release];
    [light release];
    [root release];
}

- (void) dealloc
{
    [self releaseScene];
    [super dealloc];
}
@end
