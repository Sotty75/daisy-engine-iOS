//
//  DSFontsLoader.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/7/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSFontLoader.h"

@implementation DSFontLoader

- (DSFontMap*) CreateMapFromFntFile:(NSString*)filename
{
    
    //...create an empty mesh object
    DSFontMap *newMap = [[[DSFontMap alloc] init] autorelease];
    
    // ...the element index is used as a temporary struct
    // to process the different indexes of a single vertex and build
    // just an individual index
    NSString *path = [[NSBundle mainBundle] pathForResource:filename ofType:@"fnt"];
    NSFileManager *manager = [NSFileManager defaultManager];
    
    DSTexture *fontMapTexture = [[DSTexture alloc] initWithImage:filename usingFormat:DS_FORMAT_PNG];
    newMap.Texture = fontMapTexture;
    [fontMapTexture release];
    
    if ([manager fileExistsAtPath:path])
    {
        
        // ...data structure used to store
        // an in-memory representation of the file
        // and of each line of the file
        NSError *error;
        NSString *inputFile;
        NSArray *lines;
        NSMutableArray *lineElements = nil;
        
        // ... file is read and stored in memory in an array of lines
        NSCharacterSet *face_char_set = [NSCharacterSet characterSetWithCharactersInString:@"face="];
        NSCharacterSet *size_char_set = [NSCharacterSet characterSetWithCharactersInString:@"size="];
        NSCharacterSet *id_char_set = [NSCharacterSet characterSetWithCharactersInString:@"id="];
        NSCharacterSet *xPos_char_set = [NSCharacterSet characterSetWithCharactersInString:@"x="];
        NSCharacterSet *yPos_char_set = [NSCharacterSet characterSetWithCharactersInString:@"y="];
        NSCharacterSet *width_char_set = [NSCharacterSet characterSetWithCharactersInString:@"width="];
        NSCharacterSet *height_char_set = [NSCharacterSet characterSetWithCharactersInString:@"height="];
        NSCharacterSet *xOffset_char_set = [NSCharacterSet characterSetWithCharactersInString:@"xoffset="];
        NSCharacterSet *yOffset_char_set = [NSCharacterSet characterSetWithCharactersInString:@"yoffset="];
        NSCharacterSet *xAdvance_char_set = [NSCharacterSet characterSetWithCharactersInString:@"xadvance="];
        NSCharacterSet *page_char_set = [NSCharacterSet characterSetWithCharactersInString:@"page="];
        NSCharacterSet *channel_char_set = [NSCharacterSet characterSetWithCharactersInString:@"chnl="];
        
        inputFile = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:&error];
        lines = [inputFile componentsSeparatedByString:@"\n"];
        
        //...now we process the lines one-by-one
        for (int i = 0; i < [lines count]; ++i)
        {
            lineElements = (NSMutableArray *)[[lines objectAtIndex:i] componentsSeparatedByString:@" "];
            
            if ([[lineElements objectAtIndex:0] isEqualToString:@"info"])
            {
                newMap.FileName = [[lineElements objectAtIndex:1] stringByTrimmingCharactersInSet:face_char_set];
                
                newMap.FontSize = [[[lineElements objectAtIndex:2] stringByTrimmingCharactersInSet:size_char_set] intValue];
            }
            
            if ([[lineElements objectAtIndex:0] isEqualToString:@"char"])
            {
                DSFontChar* currentChar = [[DSFontChar alloc] init];
                
                currentChar.Id = [[[lineElements objectAtIndex:1] stringByTrimmingCharactersInSet:id_char_set] intValue];
                currentChar.XPos = [[[lineElements objectAtIndex:2] stringByTrimmingCharactersInSet:xPos_char_set] intValue];
                currentChar.YPos =  1 - [[[lineElements objectAtIndex:3] stringByTrimmingCharactersInSet:yPos_char_set] intValue];
                currentChar.Width = [[[lineElements objectAtIndex:4] stringByTrimmingCharactersInSet:width_char_set] intValue];
                currentChar.Height = [[[lineElements objectAtIndex:5] stringByTrimmingCharactersInSet:height_char_set] intValue];
                currentChar.XOffset = [[[lineElements objectAtIndex:6] stringByTrimmingCharactersInSet:xOffset_char_set] intValue];
                currentChar.YOffset = [[[lineElements objectAtIndex:7] stringByTrimmingCharactersInSet:yOffset_char_set] intValue];
                currentChar.XAdvance = [[[lineElements objectAtIndex:8] stringByTrimmingCharactersInSet:xAdvance_char_set] intValue];
                currentChar.Page = [[[lineElements objectAtIndex:9] stringByTrimmingCharactersInSet:page_char_set] intValue];
                currentChar.Channel = [[[lineElements objectAtIndex:10] stringByTrimmingCharactersInSet:channel_char_set] intValue];

                currentChar.Width = currentChar.Width / newMap.Texture.Width;
                currentChar.Height = currentChar.Height / newMap.Texture.Height;
                currentChar.XPos = currentChar.XPos / newMap.Texture.Width;
                currentChar.YPos = currentChar.YPos / newMap.Texture.Height - currentChar.Height;
                
                [newMap addChar:currentChar];
            }
            else
            {
                continue;
            }
        }
        
    }
    
    
    
    return newMap;
}

- (void) scaleToUVCoords
{
    
}

#pragma mark -
#pragma mark Singleton Instance Management

static DSFontLoader *instance = nil;

+ (DSFontLoader*) getInstance
{
	@synchronized (self)
    {
		if (instance == nil)
        {
			instance = [[self alloc] init];
		}
	}
	
	return instance;
}

+ (id) allocWithZone:(NSZone *)zone
{
	@synchronized(self)
    {
		if (instance == nil)
        {
			instance = [super allocWithZone:zone];
			return instance;
		}
	}
	return nil;
}

- (id) init
{
	@synchronized(self)
	{
		if ((self = [super init]))
		{
        }
        
        return self;
    }
}

- (id) copyWithZone:(NSZone *)zone
{
	return self;
}

- (id) retain
{
	return self;
}

- (oneway void) release
{
    return;
}

- (id) autorelease
{
	return self;
}

- (NSUInteger) retainCount
{
	return NSUIntegerMax;
}



@end
