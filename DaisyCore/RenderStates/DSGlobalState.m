//
//  DSGlobalState.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/13/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGlobalState.h"
#import "DSZBufferState.h"
#import "DSAlphaState.h"
#import "DSMaterialState.h"
#import "DSFogState.h"
#import "DSCullState.h"
#import "DSShadingState.h"

// Array of global states which is populated by each specifi clobal state class.
// For example the ALPHA class in the initialization method will create a default alpha state stored
// in this array shared by all inherited classes
static NSMutableArray* DefaultGlobalState = nil;

@implementation DSGlobalState

#pragma mark -
#pragma mark Array of Defaul Global States Accessors
+ (void) setDefaultGlobalStateWith:(DSGlobalState*)defaultState forType:(int)type
{
    if (DefaultGlobalState == nil) 
    {
        [DSGlobalState initializeDefaultGlobalState];
    }

    [DefaultGlobalState replaceObjectAtIndex:type withObject:defaultState];
}

+ (DSGlobalState*) getDefaultGlobalStateForType:(int)type
{
    if (DefaultGlobalState == nil) 
    {
        [DSGlobalState initializeDefaultGlobalState];
    }

    return [DefaultGlobalState objectAtIndex:type];
}

+ (void) initializeDefaultGlobalState
{
    //...create the default global states array
    DefaultGlobalState = [[NSMutableArray alloc] initWithCapacity:DS_GLOBALSTATE_MAXSTATE];
    
    for (int i = 0; i < DS_GLOBALSTATE_MAXSTATE; i++)
        [DefaultGlobalState addObject:[[[DSGlobalState alloc] init] autorelease]];
    
    //...initialize the various default states
    DSZBufferState *defaultZBufferState = [[DSZBufferState alloc] init];
    DSAlphaState *defaultAlphaState = [[DSAlphaState alloc] init];
    DSMaterialState *defaultMaterialState = [[DSMaterialState alloc] init];
    DSFogState *defaultFogState = [[DSFogState alloc] init];
    DSCullState *defaultCullState = [[DSCullState alloc] init];
    DSShadingState *defaultShadingState = [[DSShadingState alloc] init]; 
    
    //...add the default state to the static array which will be accessed through accessor method below
    [DefaultGlobalState replaceObjectAtIndex:DS_GLOBALSTATE_ZBUFFER withObject:defaultZBufferState];
    [DefaultGlobalState replaceObjectAtIndex:DS_GLOBALSTATE_ALPHA withObject:defaultAlphaState];
    [DefaultGlobalState replaceObjectAtIndex:DS_GLOBALSTATE_MATERIAL withObject:defaultMaterialState];
    [DefaultGlobalState replaceObjectAtIndex:DS_GLOBALSTATE_FOG withObject:defaultFogState];
    [DefaultGlobalState replaceObjectAtIndex:DS_GLOBALSTATE_CULL withObject:defaultCullState];
    [DefaultGlobalState replaceObjectAtIndex:DS_GLOBALSTATE_SHADE withObject:defaultShadingState];
}

#pragma mark - 
#pragma mark Generic Instance Methods
- (DSGlobalStateType) getGlobalStateType
{
    return DS_GLOBALSTATE_UNDEFINED;
}


@end
