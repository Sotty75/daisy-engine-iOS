//
//  Chapter6Scene.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSScene.h"

#import "DSNode.h"
#import "DSLight.h"
#import "DSTriMesh.h"
#import "DSMaterialState.h"
#import "DSDiceController.h"
#import "DSInputManager.h"
#import "DSTextureEffect.h"
#import "DSBumpMapEffect.h"
#import "DSDarkMapEffect.h"
#import "DSLightMapEffect.h"
#import "DSProgramShader.h"
#import "DSLightController.h"
#import "DSPlanetRotationController.h"
#import "DSPlanetRevolutionController.h"

@interface LightMaps: DSScene
{
    //...new scene;
    DSNode *m_root;
    DSNode *m_wallNode;
    DSLight *m_light;
    DSTriMesh *m_wallMesh;
}

- (void) buildScene;

@end
