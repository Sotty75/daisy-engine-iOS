//
//  DSAnimation.h
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 3/11/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "DSViewport.h"

@interface DSAnimation : NSObject
{
@public 
    bool m_isActive;
    double m_elapsed;
    double m_timeStep;
    double m_duration;
    NSMutableArray *m_startingVisuals;
    NSMutableArray *m_endingVisuals;
}

@end
