//
//  DSTriMesh.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGeometry_New.h"
#import "DSMeshReader.h"
#import "DSMeshSurface.h"
#import "DSTextureEffect.h"

@interface DSTriMesh : DSGeometry_New
{ 
}

// TriMesh Specific Initialization Methods
- (id) initWithObjFile:(NSString*)filename applyTexture:(BOOL)isTextured;
- (void) createFromMeshSurface:(DSMeshSurface*)surface applyTexture:(BOOL)isTextured;

//...debug geometry methods
- (void) dumpGeometryInfo;

@end
