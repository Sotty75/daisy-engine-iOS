//
//  DSObject.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>

@class DSController;

@interface DSObject : NSObject
{
    NSMutableArray *m_controllersList;
}

// Controllers List setters/getters
- (void) setController:(DSController*)controller;
- (DSController*) getControllerAtIndex:(int)i;
- (void) removeController:(DSController*)controller;
- (void) removeAllControllers;
- (int) getControllerQuantity;

// Controllers list update
- (void) updateControllersWithTime:(double)appTime;
@end
