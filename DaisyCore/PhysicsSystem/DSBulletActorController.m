//
//  DSBulletActorController.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/3/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBulletActorController.h"

@implementation DSBulletActorController

#pragma mark -
#pragma mark Attached Controllers Update
- (void) updateWithTime:(double)appTime
{
    if (self.Object != nil)
    {
            DSSpatial* controlledGeometry = (DSSpatial*)self.Object;
            [controlledGeometry setWorldIsCurrent:YES];
            [controlledGeometry setWorldTransform:[m_actor getDaisyTransform]];
    }
    
    return;
}

@end
