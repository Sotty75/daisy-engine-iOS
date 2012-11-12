//
//  DS2DString.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 11/11/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSNode.h"
#import "DS2DQuad.h"
#import "DSFontMap.h"

// DS2DString is not really a geometry but a node
// having as children just entities of type DS2DQuad
@interface DS2DString : DSNode
{
    NSString *m_string;
    DSFontMap *m_fontMap;
}

@property (nonatomic, retain) NSString *String;
@property (nonatomic, retain) DSFontMap *FontMap;

// Initialization
- (id) initWithString:(NSString*)string usingFontMap:(DSFontMap*)map;

// Setters
- (void) setAlpha:(GLfloat)Alpha;
- (void) setString:(NSString *)String;
- (void) setPositionCoordX:(GLuint)x CoordY:(GLuint)y;
- (void) setScale:(GLfloat)scale;
- (void) setRotationByAngle:(GLfloat)degrees;

@end
