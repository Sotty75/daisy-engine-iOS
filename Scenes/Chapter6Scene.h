//
//  Chapter6Scene.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSScene.h"

#import "DSParametricCone.h"
#import "DSParametricSphere.h"
#import "DSParametricTorus.h"
#import "DSParametricTrefoilKnot.h"
#import "DSParametricMobiusStrip.h"
#import "DSParametricKleinBottle.h"
#import "DSMeshSurface.h"
#import "DSMeshReader.h"
#import "DSNode.h"
#import "DSLight_New.h"
#import "DSTriMesh.h"
#import "DSMaterialState.h"

@interface Chapter6Scene : DSScene 
{
    DSGeometry *knot;
    DSGeometry *meshGeometry;
    DSGeometry *disk;
    
    //...new scene;
    DSGeometry_New *meshGeometry_new;
    DSNode *root;
    DSLight_New *light;
    DSTriMesh *dice;
}

- (void) buildScene;

@end
