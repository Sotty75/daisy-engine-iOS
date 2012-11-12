//
//  DS2DString.m
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/11/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DS2DString.h"

@implementation DS2DString

@synthesize String = m_string;
@synthesize FontMap = m_fontMap;

#pragma mark -
#pragma mark Initialization

- (id) initWithString:(NSString*)string usingFontMap:(DSFontMap*)map
{
    if (self = [super init])
    {
        m_fontMap = map;

        [self setString:string];
    }
    
    return self;
}

#pragma mark -
#pragma mark Setter Methods

- (void) setString:(NSString *)String
{
    if ([m_children count] > 0)
        [m_children release];

    m_children = [[NSMutableArray alloc] initWithCapacity:[String length]];
    
    
    // Make sure the string is in ASCII format
    NSData *asciiData = [String dataUsingEncoding:NSASCIIStringEncoding allowLossyConversion:YES];
    NSString *asciiString = [[NSString alloc] initWithData:asciiData encoding:NSASCIIStringEncoding];
    
    // for each char in the string, we need to allocate a DS2DQuad geometry
    // and then add it to the list of chil items of the string node
    
    GLuint currentCharOffset = 0;
    
    for (int charIndex = 0; charIndex < [asciiString length];  charIndex++)
    {
        // get the char properties
        UniChar currentChar = [String characterAtIndex:charIndex];
        NSString *charKey = [NSString stringWithFormat:@"%d", currentChar];
        DSFontChar *currentFontChar = [m_fontMap.CharsArray objectForKey:charKey];
        CGPoint origin = CGPointMake(currentFontChar.XPos, currentFontChar.YPos);
        GLfloat width = currentFontChar.Width;
        GLfloat height = currentFontChar.Height;
        GLfloat xOffset = currentFontChar.XOffset;
        GLfloat yOffset = currentFontChar.YOffset;
        
        GLfloat pixelWidth = m_fontMap.Texture.Width * width;
        GLfloat pixelHeight = m_fontMap.Texture.Height * height;
        
        GLfloat bottom = m_fontMap.FontSize - (pixelHeight + yOffset);
        GLfloat left = currentCharOffset + xOffset;
        GLfloat top = bottom + pixelHeight;
        GLfloat right = left + pixelWidth;
        
        DS2DQuad *currentCharQuad = [[DS2DQuad alloc] initWithTexture:m_fontMap.Texture origin:origin width:width height:height];
        [currentCharQuad setVertexArrayTop:top Bottom:bottom Right:right Left:left];
        [self attachChild:currentCharQuad];
        [currentCharQuad release];
        
        currentCharOffset += currentFontChar.XAdvance;
    }
    
    [asciiString release];
    
    return;
}

- (void) setPositionCoordX:(GLuint)x CoordY:(GLuint)y
{
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    
    GLint xDelta = 0; // - settings.ScreenWidth;
    GLint yDelta = 0; // - settings.ScreenHeight;
    
    [self.LocalTransform setTranslate:GLKVector3Make(((GLfloat)xDelta)/2 + x, ((GLfloat)yDelta)/2 + y, 0)];
}

- (void) setScale:(GLfloat)scale
{
    [self.LocalTransform setScale:GLKVector3Make(scale, scale, scale)];
}

- (void) setRotationByAngle:(GLfloat)degrees
{
    GLfloat radians = 2 * PI * (degrees / 360);
    GLKMatrix3 rotation = GLKMatrix3MakeRotation(radians, 0, 0, -1);
    
    [self.LocalTransform setRotate:rotation];
}

- (void) setAlpha:(GLfloat)Alpha
{
    for (DS2DQuad *currentQuad in m_children)
    {
        [currentQuad setAlpha:Alpha];
    }
    
    return;
}


@end
