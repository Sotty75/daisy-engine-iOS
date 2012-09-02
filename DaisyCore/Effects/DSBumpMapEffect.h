//
//  DSBumpMapEffect.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 8/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSEffect.h"

@interface DSBumpMapEffect : DSEffect
{
    DSLight_New *m_light;
    
@public
    GLfloat *m_lightVectorsArray;
    GLuint m_cubeMapVBO;
}

@property (nonatomic, retain) DSLight_New* Light;

- (id) initWithPrimaryImage:(NSString*)primaryFileName withUVs:(GLfloat*)primaryUVs
                withNormalMap:(NSString*)normalMapFileName withNormalUVs:(GLfloat*)normalUVs
                withArraySize:(int)arraySize usingFormat:(DS_TEXTURE_FILE_FORMAT)fileFormat;

@end
