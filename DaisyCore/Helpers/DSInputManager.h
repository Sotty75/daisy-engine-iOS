//
//  DSInputManager.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSInputController.h"

// The input manager is a kind of disaptcher.
// controllers are added to the dispatcher which is always
// available to the application engine. It is his responsibility to notify
// controllers that some input occurred.
@interface DSInputManager : NSObject
{
    NSMutableArray* m_inputControllers;
}

@property (nonatomic, retain) NSMutableArray* Controllers;

// Singleton Instance
+ (DSInputManager *) getInstance;

- (void) setController:(DSInputController*)controller;
- (void) removeController:(DSInputController*)controller;
- (void) removeAllControllers;

@end
