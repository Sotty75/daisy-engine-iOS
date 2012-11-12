//
//  DSFontsLoader.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSFontMap.h"

@interface DSFontLoader : NSObject

// Singleton Instance
+ (DSFontLoader *) getInstance;

// Instance methods
- (DSFontMap*) CreateMapFromFntFile:(NSString*)filename;
- (void) scaleToUVCoords;

@end
