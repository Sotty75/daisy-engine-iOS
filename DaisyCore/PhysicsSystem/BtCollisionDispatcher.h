//
//  DSBtBroadphaseInterface.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "BtDefaultCollisionConfiguration.h"

@interface BtCollisionDispatcher : NSObject
{}

- (void*) getWrappedObject;
- (id) initWithCollisionConfiguration:(BtDefaultCollisionConfiguration*)configuration;

@end
