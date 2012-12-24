//
//  DSBulletActorController.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/3/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSController.h"
#import "DSBulletActor.h"
#import "DSGeometry.h"

@interface DSBulletActorController : DSController
{
    DSBulletActor *m_actor;
}

@property (nonatomic, retain) DSBulletActor* Actor;

@end
