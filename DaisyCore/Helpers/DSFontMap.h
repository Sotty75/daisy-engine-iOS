//
//  DSFontsMap.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSFontChar.h"
#import "DSTexture.h"

@interface DSFontMap : NSObject
{
    int m_charsCount;
    int m_fontSize;
    NSString *m_fileName;
    NSString *m_fontName;
    NSMutableDictionary *m_charsArray;
    
    DSTexture *m_mapTexture;

}

@property (nonatomic, readwrite) int FontSize;
@property (nonatomic, readwrite) int CharsCount;
@property (nonatomic, strong) NSString* FileName;
@property (nonatomic, strong) NSString* FontName;
@property (nonatomic, strong) NSMutableDictionary* CharsArray;
@property (nonatomic, strong) DSTexture *Texture;

- (void) addChar:(DSFontChar *)newChar;
- (DSFontChar *) getCharById:(int)idValue;

@end
