//
//  DSFontChar.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DSFontChar : NSObject
{
    int m_id;
    float m_xPos;
    float m_yPos;
    float m_width;
    float m_height;
    int m_xOffset;
    int m_yOffset;
    int m_xAdvance;
    int m_page;
    int m_channel;
}

@property (nonatomic, readwrite) int Id;
@property (nonatomic, readwrite) float XPos;
@property (nonatomic, readwrite) float YPos;
@property (nonatomic, readwrite) float Width;
@property (nonatomic, readwrite) float Height;
@property (nonatomic, readwrite) int XOffset;
@property (nonatomic, readwrite) int YOffset;
@property (nonatomic, readwrite) int XAdvance;
@property (nonatomic, readwrite) int Page;
@property (nonatomic, readwrite) int Channel;

@end
