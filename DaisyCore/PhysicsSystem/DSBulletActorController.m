//
//  DSBulletActorController.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/3/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBulletActorController.h"

@implementation DSBulletActorController

@synthesize Actor = m_actor;

#pragma mark -
#pragma mark Attached Controllers Update
- (void) updateWithTime:(double)appTime
{
    if (self.Object != nil)
    {
            DSSpatial* controlledGeometry = (DSSpatial*)self.Object;
            [controlledGeometry setWorldIsCurrent:YES];
            [controlledGeometry setWorldTransform:[m_actor getWorldTransform]];
    }
    
    return;
}

- (void) dealloc
{
    [m_actor release];
    [super dealloc];
}
@end
