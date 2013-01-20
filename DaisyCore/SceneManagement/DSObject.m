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
    if (m_controllersList == nil)
    {
        m_controllersList = [[NSMutableArray alloc] initWithCapacity:1];
    }

    [controller setObject:self];
    [m_controllersList addObject:controller];
}

- (DSController*) getControllerAtIndex:(int)i
{
    if (m_controllersList != nil)
    {
        return [m_controllersList objectAtIndex:i];
    }
    
    return nil;
}

- (void) removeController:(DSController*)controller
{
    if (m_controllersList != nil)
    {
        for (DSController* currentController in m_controllersList)
        {
            if ([currentController isEqual:controller])
                [m_controllersList removeObject:controller];
            
            break;
        }
        
        if ([m_controllersList count] == 0)
        {
            [m_controllersList release];
        }
    }
    
    
    return;
}

- (void) removeAllControllers
{
    if (m_controllersList != nil)
    {
        [m_controllersList removeAllObjects];
        [m_controllersList release];
    }
    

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
        m_controllersList = nil;
    }
    
    return self;
}

- (void) dealloc
{
    if (m_controllersList != nil) 
        [m_controllersList release];
        
    [super dealloc];
}


@end
