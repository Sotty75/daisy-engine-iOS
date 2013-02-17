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

typedef enum tag_DS_STRING_ALIGNMENT
{
    DS_STRING_LEFT_ALIGNED,
    DS_STRING_RIGHT_ALIGNED,
    DS_STRING_CENTER_ALIGNED
}
DS_STRING_ALIGNMENT;

// DS2DString is not really a geometry but a node
// having as children just entities of type DS2DQuad
@interface DS2DString : DSNode
{
    NSString *m_string;
    DSFontMap *m_fontMap;
    GLuint m_stringLenght;
    DS_STRING_ALIGNMENT m_alignment;

    GLfloat m_charScale;
    GLuint m_xPos, m_yPos;
}

@property (nonatomic, strong) NSString *String;
@property (nonatomic, strong) DSFontMap *FontMap;
@property (nonatomic, readwrite) DS_STRING_ALIGNMENT Alignment;

// Initialization
- (id) initWithString:(NSString*)string usingFontMap:(DSFontMap*)map withAlignement:(DS_STRING_ALIGNMENT)alignment;

// Setters
- (void) setAlpha:(GLfloat)Alpha;
- (void) setString:(NSString *)String;
- (void) setPositionCoordX:(GLuint)x CoordY:(GLuint)y;
- (void) setScale:(GLfloat)scale;
- (void) setRotationByAngle:(GLfloat)degrees;

@end
