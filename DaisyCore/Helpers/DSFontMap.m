//
//  DSFontsMap.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSFontMap.h"



@implementation DSFontMap

@synthesize FileName = m_fileName;
@synthesize FontName = m_fontName;
@synthesize FontSize = m_fontSize;
@synthesize CharsCount = m_charsCount;
@synthesize CharsArray = m_charsArray;
@synthesize Texture = m_mapTexture;

- (id) init
{
    if (self = [super init])
    {
        m_fileName = nil;
        m_fontName = nil;
        m_charsCount = 0;
        m_fontSize = 0;
        m_charsArray = [[NSMutableDictionary alloc] init];
        m_mapTexture = nil;
    }
    
    return self;
}

- (void) dealloc
{
    [m_charsArray release];
    [super dealloc];
}

- (void) addChar:(DSFontChar *)newChar
{
    if (newChar == nil)
        return;
    
    m_charsCount++;
    
    NSString *charKey = [NSString stringWithFormat:@"%d", newChar.Id];
    [m_charsArray setValue:newChar forKey:charKey];
}

- (DSFontChar *) getCharById:(int)idValue
{
    return [m_charsArray valueForKey:[NSString stringWithFormat:@"%d", idValue]];
}

@end
