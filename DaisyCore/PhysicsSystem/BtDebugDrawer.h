//
//  BtDebugDrawer.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/23/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum tag_DS_DEBUG_MODE
{
    DS_DEBUG_MODE_NONE,
    DS_DEBUG_MODE_WIREFRAME,
    DS_DEBUG_MODE_UNDEFINED
}
DS_DEBUG_MODE;

@interface BtDebugDrawer : NSObject
{
}

// Wrapping Entities
- (void*) getWrappedObject;
- (void) setDebugMode:(DS_DEBUG_MODE)mode;
@end
