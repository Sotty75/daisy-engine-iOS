//
//  LightMaps.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSScene.h"

@interface LightMaps : DSScene
{
//...new scene;
    DSNode *m_root;
    DSNode *m_earthNode;
    DSNode *m_moonNode;
    DSLight *m_light;
    DSProgramShader *m_standardShader;
}

- (void) buildScene;

@end
