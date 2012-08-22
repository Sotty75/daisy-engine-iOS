//
//  NodesBasedTestScene.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 7/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Daisy.h"

@interface SolarSystemScene : NSObject
{
    DSNode *m_rootNode;
}

- (DSNode *) getRootNode;

@end
