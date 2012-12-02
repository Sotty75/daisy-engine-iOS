//
//  DSBtBroadphaseInterface.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "BtRigidBodyConstructionInfo.h"
#import "DSTransformation.h"

@interface BtRigidBody : NSObject
{
    DSTransformation *m_worldTransform;
}

- (void*) getWrappedObject;
- (id) initWothRigidBodyCI:(BtRigidBodyConstructionInfo*)ci;

- (DSTransformation*) getWorldTransform;
@end
