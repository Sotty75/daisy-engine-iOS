//
//  DSNode.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/30/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSSpatial.h"

@interface DSNode : DSSpatial
{
    NSMutableArray *m_children;         //...array of child nodes
    int m_usedSlots;                         //...number of slots with non-null child objects (Node - Geometry...)
}

// Hierarchy Management Methods
- (id) initWithSize:(int)size;
- (int) getQuantity;
- (int) getUsed;
- (int) attachChild:(DSSpatial*)child;
- (int) detachChild:(DSSpatial*)child;
- (DSSpatial*) detachChildAtIndex:(int)i;
- (DSSpatial*) setChild:(DSSpatial*)child atIndex:(int)i;
- (DSSpatial*) getChildAtIndex:(int)i;

// Geometric Updates Methods (Spatial)
- (void) updateWorldDataWithTimeStep:(GLfloat)timeStep;
- (void) updateWorldBound;

// Render State Update
- (void) propagateStateToChildren:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack;

// Draw Scene Methods
- (void) drawWithRenderer:(DSRenderer*)renderer noCullEnabled:(BOOL)noCull;

// Debug information
- (void) dumpNodes;
@end
