//
//  DSObject.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/22/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSObject.h"
#import "DSController.h"

@implementation DSObject

#pragma mark - 
#pragma mark Setters and Getters Methods

- (void) setController:(DSController*)controller
{
    [controller setObject:self];
    [m_controllersList addObject:controller];
}

- (DSController*) getControllerAtIndex:(int)i
{
    return [m_controllersList objectAtIndex:i];
}

- (void) removeController:(DSController*)controller
{
    for (DSController* currentController in m_controllersList)
    {
        if ([currentController isEqual:controller])
            [m_controllersList removeObject:controller];
        
        break;
    }
    
    return;
}

- (void) removeAllControllers
{
    [m_controllersList removeAllObjects];

    return;
}

- (int) getControllerQuantity
{
    return [m_controllersList count];
}

#pragma mark - 
#pragma mark update controller method
- (void) updateControllersWithTime:(double)appTime
{
    // updated controllers attached to node
    if (m_controllersList != nil)
    {
        for (DSController* currentController in m_controllersList)
            [currentController updateWithTime:appTime];
    }

    
    return;
}

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init])
    {
        m_controllersList = [[NSMutableArray alloc] init];
    }
    
    return self;
}

- (void) dealloc
{
    [m_controllersList release];
    [super dealloc];
}


@end
