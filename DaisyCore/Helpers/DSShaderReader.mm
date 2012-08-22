//
//  DSShaderReader.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 2/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSShaderReader.h"

@implementation DSShaderReader

- (const char *) GetShaderFromFile:(NSString *)filename
{
    NSString *shaderPath = [[NSBundle mainBundle] pathForResource:filename ofType:@"glsl"];
    NSError *error;
    m_shaderString = [NSString stringWithContentsOfFile:shaderPath encoding:NSUTF8StringEncoding error:&error];
    
    if (!m_shaderString)
    {
        NSLog(@"Error loading shader: %@", error.localizedDescription);
        exit(1);
    }
    
    return [m_shaderString UTF8String];
}

@end
