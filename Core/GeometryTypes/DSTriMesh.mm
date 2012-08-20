//
//  DSTriMesh.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSTriMesh.h"

@implementation DSTriMesh

@synthesize TrianglesCount = m_trianglesCount;

- (id) initWithObjFile:(NSString*)filename
{
    DSMeshReader *reader = [[DSMeshReader alloc] init];
    DSMeshSurface *surface = [reader CreateMeshFromObj:filename];
    
    if (self = [super initWithArray:surface.InterleavedArray withIndexes:surface.IndexesArray elementsCount:surface.VertexCount indexesCount:surface.IndexesArraySize usingGeometryFormat:DS_GEOMETRYFORMAT_VNT usingGeometryType:DS_GEOMETRYTYPE_TRIMESH])
    {
        self.TrianglesCount = [surface getTriangleIndexCount];
        
        // attach effect object to DSTriMesh with a texture
        // DSTexture* texture = [[DSTexture alloc] initWithImage:surface.TextureName usingFormat:surface.TextureFormat];
        // DSEffect* effect = [[DSEffect alloc] init];
     
        // add texture to effect
        // [effect addTexture:texture];
        
        // attach effect to DsTriMesh
        // [self setEffect:effect];
        
        // [texture release];
        // [effect release];
    }
    
    [reader release];
    return self;
}


- (void) updateModelNormals
{
    //...alloc memory for new normals and vertex array
    // m_normalsArray = (GLfloat*)malloc(3*self.ElementsCount*sizeof(GLfloat));
    m_vertexArray = (GLfloat*)malloc(3*self.ElementsCount*sizeof(GLfloat));
    
    int k = 0;
    for (int i = 0; i < self.ElementsCount; i = i + 8)
    {
        m_vertexArray[k++] = self.InterleavedArray[8*i+0];
        m_vertexArray[k++] = self.InterleavedArray[8*i+1];
        m_vertexArray[k++] = self.InterleavedArray[8*i+2];
    }
    
    k = 0;
    for (int i = 0; i < self.ElementsCount; i = i + 1)
    {
        NSLog(@"Vx Vy Vz : %f %f %f", m_vertexArray[k++], m_vertexArray[k++], m_vertexArray[k++]);
    }
    
    
    
    //...evaluate each normal components for each element
    for (int i = 0; i < self.IndexesArraySize; i++)
    {
        GLKVector3 newVertexNormal;
        
        newVertexNormal.x = 0;
        newVertexNormal.y = 0;
        newVertexNormal.z = 0;
        
        GLuint currentVertexIndex = self.IndexesArray[i];
        
        // rescan all faces, if the face contains our vertex, process it
        for (int j = 0; j < self.IndexesArraySize; j = j+3)
        {
            
                        
            if (self.IndexesArray[i] == self.IndexesArray[j]   ||
                self.IndexesArray[i] == self.IndexesArray[j+1] ||
                self.IndexesArray[i] == self.IndexesArray[j+2] )
            {
                
                GLKVector3 v1 = GLKVector3Make(m_vertexArray[self.IndexesArray[j]],
                                                       m_vertexArray[self.IndexesArray[j]+1],
                                                       m_vertexArray[self.IndexesArray[j]+2]);
                
                GLKVector3 v2 = GLKVector3Make(m_vertexArray[self.IndexesArray[j+1]],
                                                       m_vertexArray[self.IndexesArray[j+1]+1],
                                                       m_vertexArray[self.IndexesArray[j+1]+2]);
                
                GLKVector3 v3 = GLKVector3Make(m_vertexArray[self.IndexesArray[j+2]],
                                                       m_vertexArray[self.IndexesArray[j+2]+1],
                                                       m_vertexArray[self.IndexesArray[j+2]+2]);

                                
                GLKVector3 l1, l2;       // triangle sides
                
                l1 = GLKVector3Subtract(v2, v1);
                l2 = GLKVector3Subtract(v3, v1);
                
                // if l1 and l2 are parallel, don't process this surface
                GLKVector3 surfaceNormal = GLKVector3CrossProduct(l1, l2);
                surfaceNormal = GLKVector3Normalize(surfaceNormal);
                
                //...sum the surface normal to the current normal, the sum is the new vertex normal
                newVertexNormal = GLKVector3Add(newVertexNormal, surfaceNormal);
                
            }
        }
        
        newVertexNormal = GLKVector3Normalize(newVertexNormal);
        
        if (GLKVector3Length(newVertexNormal) != 0)
            newVertexNormal = GLKVector3Normalize(newVertexNormal);
        
        
        self.InterleavedArray[8*currentVertexIndex+3] = newVertexNormal.x;
        self.InterleavedArray[8*currentVertexIndex+4] = newVertexNormal.y;
        self.InterleavedArray[8*currentVertexIndex+5] = newVertexNormal.z;
    }
    
    //...free memory taken by the normals array
    free(m_vertexArray);
}

@end
