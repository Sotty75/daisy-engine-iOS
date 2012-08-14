//
//  DSStack.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DSStack : NSObject
{
    NSMutableArray *m_array;
    int m_count;
}

@property (nonatomic, readonly) int Count;
@property (nonatomic, retain) NSMutableArray *Array;

- (void) push:(id)item;
- (id) pop;
- (void) clear;
- (id) getTop;

@end
