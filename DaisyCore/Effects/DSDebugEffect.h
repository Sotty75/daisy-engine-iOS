//
//  DSDebugEffect.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 9/17/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSEffect.h"
#import "DSTriMesh.h"

@interface DSDebugEffect : DSEffect
{
    GLint m_normalsDebugArraySizeInFloats;
    GLint m_tangentsDebugArraySizeInFloats;
    DSProgramShader *m_uniformColorShader;
    
@public
    GLuint m_normalsDebugArrayVBO;
    GLuint m_tangentsDebugArrayVBO;
    GLfloat *m_normalsDebugArray;
    GLfloat *m_tangentsDebugArray;
}

@property (nonatomic, readonly) GLint NormalsDebugArraySizeInFloats;
@property (nonatomic, readonly) GLint TangentsDebugArraySizeInFloats;
@property (nonatomic, retain) DSProgramShader *UniformColorShader;

- (void) enableUniformColorShader;

@end
