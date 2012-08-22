//
//  DSScene.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSGeometry.h"
#import "DSObject.h"

@interface DSScene : DSObject
{
}

- (void) render;
- (DSSpatial *) getRootNode;

@end
