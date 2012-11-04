//
//  DSTriMesh.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSTriMesh.h"
#import "DSAlphaState.h"

@implementation DSTriMesh

- (id) initWithObjFile:(NSString*)filename applyTexture:(BOOL)isTextured
{
    if (self = [super init])
    {
        DSMeshReader *reader = [[DSMeshReader alloc] init];
        DSMeshSurface *surface = [reader CreateMeshFromObj:filename];
        
        // Populate mesh data
        [self createFromMeshSurface:surface applyTexture:isTextured];
        
        // Initialize the geometry state and the bounding volumes
        [self initializeGeometryState];
        
        [reader release];
    }
    
    return self;
}


- (void) createFromMeshSurface:(DSMeshSurface*)surface applyTexture:(BOOL)isTextured
{
    m_geometryType = DS_GEOMETRYTYPE_TRIMESH;
    m_geometryFormat = DS_GEOMETRYFORMAT_V3_N3;
    m_vertexCount = surface.VertexCount;
    m_indexesCount = surface.IndexesArraySize;
    
    [self calculateOffsetsAndStrideByFormat:m_geometryFormat];
    m_interleavedArraySizeInFloats = (m_stride / sizeof(GLfloat)) * m_vertexCount;
    GLuint floats = m_stride / sizeof(GLfloat);
    
    // Create interleaved and indexes array
    m_interleavedArray = (GLfloat*)malloc(m_interleavedArraySizeInFloats * sizeof(GLfloat));
    m_indexesArray = (GLuint*)malloc(m_indexesCount * sizeof(GLuint));
    
    // Fill the indexes array
    memcpy(m_indexesArray, surface->m_indexesArray, m_indexesCount * sizeof(GLuint));
    
    // Fill interleaved array
    for (int currentVertex = 0; currentVertex < m_vertexCount; currentVertex++)
    {
        // Fill vertex data
        m_interleavedArray[floats * currentVertex + 0] = surface->m_vertexArray[3 * currentVertex + 0];
        m_interleavedArray[floats * currentVertex + 1] = surface->m_vertexArray[3 * currentVertex + 1];
        m_interleavedArray[floats * currentVertex + 2] = surface->m_vertexArray[3 * currentVertex + 2];
        
        // Fill normals data
        m_interleavedArray[floats * currentVertex + 3] = surface->m_normalsArray[3 * currentVertex + 0];
        m_interleavedArray[floats * currentVertex + 4] = surface->m_normalsArray[3 * currentVertex + 1];
        m_interleavedArray[floats * currentVertex + 5] = surface->m_normalsArray[3 * currentVertex + 2];
    }
    

    if (isTextured)
    {
        // Create texture effect and bind it to the mesh
        DSTexture* texture = [[DSTexture alloc] initWithImage:surface.TextureName usingFormat:surface.TextureFormat];
        DSTextureEffect* effect = [[DSTextureEffect alloc] initWithTexture:texture withUVs:surface->m_textureUVArray withArraySize:surface.TextureUVArraySize];
        [self setEffect:effect];
        [texture release];
        [effect release];
    }
    
    return;
}

- (void) updateNormals
{
/*
    //...alloc memory for new normals and vertex array
    // m_normalsArray = (GLfloat*)malloc(3*self.ElementsCount*sizeof(GLfloat));
    m_vertexArray = (GLfloat*)malloc(3*self.VertexCount*sizeof(GLfloat));
    
    int k = 0;
    for (int i = 0; i < self.VertexCount; i = i + 8)
    {
        m_vertexArray[k++] = self.InterleavedArray[8*i+0];
        m_vertexArray[k++] = self.InterleavedArray[8*i+1];
        m_vertexArray[k++] = self.InterleavedArray[8*i+2];
    }
    
    k = 0;
    
    
    for (int i = 0; i < self.VertexCount; i = i + 1)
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
 */
}

#pragma mark -
#pragma mark Debug Methods

- (void) dumpGeometryInfo
{
    for (int i = 0; i < m_indexesCount; ++i)
    {
        NSLog(@"Curent Index Index: %d", i);
        NSLog(@"Current Index: %d", m_indexesArray[i]);
        
        int vertexIndex = m_indexesArray[i];
        
        NSLog(@"Vx Vy Vz : %f %f %f",   m_interleavedArray[m_vertexSize * vertexIndex + 0],
                                        m_interleavedArray[m_vertexSize * vertexIndex + 1],
                                        m_interleavedArray[m_vertexSize * vertexIndex + 2]);
        
        NSLog(@"Nx Ny Vz : %f %f %f", m_interleavedArray[m_vertexSize * vertexIndex + 3],
                                      m_interleavedArray[m_vertexSize * vertexIndex + 4],
                                      m_interleavedArray[m_vertexSize * vertexIndex + 5]);
        
        GLuint activeTextureUnits = m_geometryFormat - (DS_GEOMETRYFORMAT_V3_N3_TAN4_TEX2_X1 - 1);
        
        if (activeTextureUnits > 0)
        {
            for (int unit = 0; unit < activeTextureUnits; unit++)
            {
                GLuint tangentOffset = m_offsets.TangentOffset[unit] / sizeof(GLfloat);
                GLuint textureOffset = m_offsets.TextureOffset[unit] / sizeof(GLfloat);
                
                NSLog(@"TANx TANy TANz TANw: %f %f %f %f",
                      m_interleavedArray[m_vertexSize * vertexIndex + tangentOffset + 0],
                      m_interleavedArray[m_vertexSize * vertexIndex + tangentOffset + 1],
                      m_interleavedArray[m_vertexSize * vertexIndex + tangentOffset + 2],
                      m_interleavedArray[m_vertexSize * vertexIndex + tangentOffset + 3]);
                
                NSLog(@"Texture U V: %f %f",
                      m_interleavedArray[m_vertexSize * vertexIndex + textureOffset + 0],
                      m_interleavedArray[m_vertexSize * vertexIndex + textureOffset + 0]);
            }
        }
    }
    
    return;
}

- (void) updateModelTangentsForUnit:(GLuint)textureUnit
{
    //...stride anf offsets by float
    GLuint strideByFloat = m_stride / sizeof(GLfloat);
    GLuint normalOffset = m_offsets.NormalOffset / sizeof(GLfloat);
    GLuint textureUVOffset = m_offsets.TextureOffset[textureUnit] / sizeof(GLfloat);
    GLuint tangentOffset = m_offsets.TangentOffset[textureUnit] / sizeof(GLfloat);

    //...reserve memory for tangents
    GLfloat* tan1 = malloc(3 * m_vertexCount * sizeof(GLfloat));
    GLfloat* tan2 = malloc(3 * m_vertexCount * sizeof(GLfloat));
    
    for (int i = 0; i < 3 * m_vertexCount; i++)
    {
        tan1[i] = 0;
        tan2[i] = 0;
    }
    
    GLKVector3 v1, v2, v3;
    GLKVector2 w1, w2, w3;
        
    for (int i = 0; i < m_indexesCount; i = i+3)
    {
        GLuint i0 = m_indexesArray[i+0];
        GLuint i1 = m_indexesArray[i+1];
        GLuint i2 = m_indexesArray[i+2];
        
        v1 = GLKVector3Make(m_interleavedArray[strideByFloat * (i0) + 0],
                            m_interleavedArray[strideByFloat * (i0) + 1],
                            m_interleavedArray[strideByFloat * (i0) + 2]);
        
        v2 = GLKVector3Make(m_interleavedArray[strideByFloat * (i1) + 0],
                            m_interleavedArray[strideByFloat * (i1) + 1],
                            m_interleavedArray[strideByFloat * (i1) + 2]);
        
        v3 = GLKVector3Make(m_interleavedArray[strideByFloat * (i2) + 0],
                            m_interleavedArray[strideByFloat * (i2) + 1],
                            m_interleavedArray[strideByFloat * (i2) + 2]);
        
        w1 = GLKVector2Make(m_interleavedArray[strideByFloat * i0 + textureUVOffset + 0],
                            m_interleavedArray[strideByFloat * i0 + textureUVOffset + 1]);
        w2 = GLKVector2Make(m_interleavedArray[strideByFloat * i1 + textureUVOffset + 0],
                            m_interleavedArray[strideByFloat * i1 + textureUVOffset + 1]);
        w3 = GLKVector2Make(m_interleavedArray[strideByFloat * i2 + textureUVOffset + 0],
                            m_interleavedArray[strideByFloat * i2 + textureUVOffset + 1]);
        
        GLfloat x1 = v2.x - v1.x;
        GLfloat x2 = v3.x - v1.x;
        GLfloat y1 = v2.y - v1.y;
        GLfloat y2 = v3.y - v1.y;
        GLfloat z1 = v2.z - v1.z;
        GLfloat z2 = v3.z - v1.z;
        GLfloat s1 = w2.x - w1.x;
        GLfloat s2 = w3.x - w1.x;
        GLfloat t1 = w2.y - w1.y;
        GLfloat t2 = w3.y - w1.y;
        
        GLfloat r = 1.0F / (s1 * t2 - s2 * t1);
        
        GLKVector3 sdir = GLKVector3Make((t2 * x1 - t1 * x2) * r,
                                         (t2 * y1 - t1 * y2) * r,
                                         (t2 * z1 - t1 * z2) * r);
        
        GLKVector3 tdir = GLKVector3Make((s1 * x2 - s2 * x1) * r,
                                         (s1 * y2 - s2 * y1) * r,
                                         (s1 * z2 - s2 * z1) * r);
        
        tan1[i0+0] += sdir.x;
        tan1[i0+1] += sdir.y;
        tan1[i0+2] += sdir.z;
        
        tan1[i1+0] += sdir.x;
        tan1[i1+1] += sdir.y;
        tan1[i1+2] += sdir.z;
        
        tan1[i2+0] += sdir.x;
        tan1[i2+1] += sdir.y;
        tan1[i2+2] += sdir.z;
        
        tan2[i0+0] += tdir.x;
        tan2[i0+1] += tdir.y;
        tan2[i0+2] += tdir.z;
        
        tan2[i1+0] += tdir.x;
        tan2[i1+1] += tdir.y;
        tan2[i1+2] += tdir.z;
        
        tan2[i2+0] += tdir.x;
        tan2[i2+1] += tdir.y;
        tan2[i2+2] += tdir.z;
    }
    
    for (long a = 0; a < m_vertexCount; a++)
    {
        GLKVector3 n = GLKVector3Make(m_interleavedArray[strideByFloat*a + normalOffset + 0],
                                      m_interleavedArray[strideByFloat*a + normalOffset + 1],
                                      m_interleavedArray[strideByFloat*a + normalOffset + 2]);
        
        GLKVector3 t = GLKVector3Make(tan1[a+0], tan1[a+1], tan1[a+2]);
        
        // Gram-Schmidt orthogonalize
        GLKVector3 tangent = GLKVector3Subtract(t, GLKVector3MultiplyScalar(n, GLKVector3DotProduct(n, t)));
        tangent = GLKVector3Normalize(tangent);
        m_interleavedArray[strideByFloat * a + tangentOffset + 0] = tangent.x;
        m_interleavedArray[strideByFloat * a + tangentOffset + 1] = tangent.y;
        m_interleavedArray[strideByFloat * a + tangentOffset + 2] = tangent.z;
        
        // Calculate handedness
        GLfloat wComponent = 1;
        if (GLKVector3DotProduct(GLKVector3CrossProduct(n, tangent), GLKVector3Make(tan2[a], tan2[a+1], tan2[a+2])) < 0)
            wComponent = -1;
        
        m_interleavedArray[strideByFloat * a + tangentOffset + 3] = wComponent;
    }
    
    free(tan1);
    free(tan2);
    
    return;
}


@end
