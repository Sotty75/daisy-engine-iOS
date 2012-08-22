//
//  DSGeometry.h
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DSTypes.h"
#import "DSSurface.h"
#import "DSGlobalSettings.h"
#import "DSResourceManager.h"
#import "DSShaderManager.h"
#import "DSSpatial.h"
#import "DSGlobalState.h"
#import "DSMeshSurface.h"

@interface DSGeometry : NSObject 
{
    DSResourceManager *m_resourceManager;
    DSOpenGLVersion m_rendererVersion;

@public
    NSString *drawableName;
    GLuint VertexBuffer;
    GLuint IndexBuffer;
    int IndexCount;
    GLuint m_gridTexture;
    
    //...OpenGL20 Transform and attributes
    DSShaderManager *m_shaderManager;
    GLfloat translation;
    
    //..OpenGL11 Transform and attributes
    GLKMatrix4 m_translation;
}

- (void) createFromMesh:(DSMeshSurface*)mesh;
- (void) createFromSurface:(DSSurface*)surface withTexture:(NSString *)filename;
- (void) setQuartzTexture;
- (void) setTextureFromFile:(NSString *)filename ofType:(NSString*)filetype usingPot:(BOOL)potEnabled;
- (void) setPngTexture:(NSString *)filename;
- (void) setPrvTexture:(NSString *)filename;                            
- (void) render;

@end