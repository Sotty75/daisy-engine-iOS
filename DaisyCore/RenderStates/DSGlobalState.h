//
//  DSGlobalState.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//


#import <Foundation/Foundation.h>
#import "GLKit/GLKit.h"
#import "DSTypes.h"
#import "DSObject.h"

@class DSZBufferState;
@class DSAlphaState;
@class DSMaterialState;
@class DSFogState;
@class DSCullState;
@class DSShadingState;

@interface DSGlobalState : DSObject
{
}

- (DSGlobalStateType) getGlobalStateType;

//...accessor method for class variable default global state
+ (void) initializeDefaultGlobalState;
+ (void) setDefaultGlobalStateWith:(DSGlobalState*)defaultState forType:(int)type;
+ (DSGlobalState*) getDefaultGlobalStateForType:(int)type;                                                                  

@end
