//
//  DSDarkMapEffect.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 10/11/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSEffect.h"

@interface DSLightMapEffect : DSEffect
{
    GLfloat *m_primaryArray;
    GLfloat *m_lightMapArray;
}

- (id) initWithPrimaryImage:(NSString*)primary withUVs:(GLfloat*)primaryUVs
         withSecondaryImage:(NSString*)darkMap withMapUVs:(GLfloat*)lightMapUVs
              withArraySize:(int)arraySize usingFormat:(DS_TEXTURE_FILE_FORMAT)fileFormat;

@end
