//
//  DSGestureManager.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/9/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "DSTypes.h"
#import "DSViewport.h"

@interface DSGlobalSettings : NSObject
{
    DSOpenGLVersion m_rendererVersion;
    DSViewport *m_currentViewport;
    
    GLuint m_screenWidth;
    GLuint m_screenHeight;
    GLuint m_renderTextureWidth;
    GLuint m_renderTextureHeight;
    GLfloat m_elapsedSeconds;
    
    BOOL m_forceES1;
}

@property (nonatomic) DSOpenGLVersion RendererVersion;
@property (nonatomic, strong) DSViewport *CurrentViewport;
@property (nonatomic, readwrite) GLuint ScreenWidth;
@property (nonatomic, readwrite) GLuint ScreenHeight;
@property (nonatomic, readwrite) GLuint RenderTextureWidth;
@property (nonatomic, readwrite) GLuint RenderTextureHeight;
@property (nonatomic, readwrite) GLfloat ElapsedSeconds;
@property (nonatomic, readwrite) BOOL ForceES1;

// Singleton Instance
+ (DSGlobalSettings *) getInstance;

@end



