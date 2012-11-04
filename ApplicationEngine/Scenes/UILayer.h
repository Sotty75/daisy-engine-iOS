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
#import "DSLight.h"
#import "DSTriMesh.h"
#import "DSMaterialState.h"
#import "DSDiceController.h"
#import "DSInputManager.h"
#import "DSTextureEffect.h"
#import "DSBumpMapEffect.h"
#import "DSProgramShader.h"
#import "DSLightController.h"
#import "DSPlanetRotationController.h"
#import "DSPlanetRevolutionController.h"
#import "DS2DQuad.h"

@interface UILayer : DSScene
{
    //...new scene;
    DSNode *m_root;
    DS2DQuad *m_quadTest;
    DSLight *m_light;
}

- (void) buildScene;

@end
