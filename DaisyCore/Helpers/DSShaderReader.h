//
//  DSShaderReader.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 2/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface DSShaderReader : NSObject
{
@private    
    NSString *m_shaderString;
}

- (const char *) GetVertexShaderFromFile:(NSString *)filename;
- (const char *) GetFragmentShaderFromFile:(NSString *)filename;

@end
