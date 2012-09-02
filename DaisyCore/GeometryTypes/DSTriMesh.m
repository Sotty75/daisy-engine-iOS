//
//  DSTriMesh.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/12/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSTriMesh.h"

@implementation DSTriMesh

- (id) initWithObjFile:(NSString*)filename
{
    DSMeshReader *reader = [[DSMeshReader alloc] init];
    DSMeshSurface *surface = [reader CreateMeshFromObj:filename];
    
    if (self = [super initWithArray:surface.InterleavedArray withIndexes:surface.IndexesArray vertexCount:surface.VertexCount indexesCount:surface.IndexesArraySize usingGeometryFormat:DS_GEOMETRYFORMAT_VN usingGeometryType:DS_GEOMETRYTYPE_TRIMESH])
    {
        //...set the triangles count
        m_trianglesCount = self.IndexesArraySize / 3;
        
        // attach effect object to DSTriMesh with a texture
        DSTexture* texture = [[DSTexture alloc] initWithImage:surface.TextureName usingFormat:surface.TextureFormat];
        DSTextureEffect* effect = [[DSTextureEffect alloc] initWithTexture:texture
                                                                   withUVs:surface.TextureUVArray
                                                             withArraySize:surface.TextureUVArraySize];
             
        // attach effect to DsTriMesh
        [self setEffect:effect];
        
        [texture release];
        [effect release];
        
        //...calculate the mesh tangent space array
        if ([effect.Textures count] > 0)
        {
            [self calculateTangentArrayForTextureUnit:0];
        }

    }
    
    [reader release];
    return self;
}

- (void) calculateNormalsArray
{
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
}

- (void) calculateTangentArrayForTextureUnit:(GLuint)unit
{
    //...calculation is meaningful only if the texture is present
    if (self.Effect != nil && [self.Effect.Textures count] > unit)
    {
        
        if (m_tangentArray != nil)
            free(m_tangentArray);
        
        m_tangentArray = malloc(4*m_vertexCount*sizeof(GLfloat));
        
        // ...get a pointer to texture UVs array
        GLfloat *textureUVs = [[self.Effect.TexturesUVs objectAtIndex:unit] pointerValue];
     
        GLfloat* tan1 = malloc(3*(m_vertexCount) * sizeof(GLfloat));
        GLfloat* tan2 = malloc(3*(m_vertexCount) * sizeof(GLfloat));
        
        for (int i = 0; i < 3*m_vertexCount; i++)
        {
            tan1[i] = 0;
            tan2[i] = 0;
        }
        
        GLKVector3 v1, v2, v3;
        GLKVector2 w1, w2, w3;
        
        GLuint strideByFloat = m_stride / sizeof(GLfloat);
        
        for (int i = 0; i < m_indexesArraySize; i = i+3)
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
            
            w1 = GLKVector2Make(textureUVs[i0+0], textureUVs[i0+1]);
            w2 = GLKVector2Make(textureUVs[i1+0], textureUVs[i1+1]);
            w3 = GLKVector2Make(textureUVs[i2+0], textureUVs[i2+1]);
            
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
            GLKVector3 n = GLKVector3Make(m_interleavedArray[strideByFloat*a+3],
                                          m_interleavedArray[strideByFloat*a+4],
                                          m_interleavedArray[strideByFloat*a+5]);
            
            
            
            GLKVector3 t = GLKVector3Make(tan1[a+0], tan1[a+1], tan1[a+2]);
            
            // Gram-Schmidt orthogonalize
            GLKVector3 tangent = GLKVector3Subtract(t, GLKVector3MultiplyScalar(n, GLKVector3DotProduct(n, t)));
            tangent = GLKVector3Normalize(tangent);
            m_tangentArray[4*a+0] = tangent.x;
            m_tangentArray[4*a+1] = tangent.y;
            m_tangentArray[4*a+2] = tangent.z;
            
            // Calculate handedness
            GLfloat wComponent = 1;
            
            if (GLKVector3DotProduct(GLKVector3CrossProduct(n, tangent), GLKVector3Make(tan2[a], tan2[a+1], tan2[a+2])) < 0)
                wComponent = -1;
            
            m_tangentArray[4*a+3] = wComponent;
        }
        
        free(tan1);
        free(tan2);
    }
    
    return;
}


#pragma mark -
#pragma mark Debug Methods

- (void) dumpGeometryInfo
{
    int l = 0;
    
    for (int i = 0; i < self.VertexCount; i = i + 1)
    {
        
        NSLog(@"Vx Vy Vz : %f %f %f", m_interleavedArray[m_stride*i+0], m_interleavedArray[m_stride*i+1], m_interleavedArray[m_stride*i+2]);
        NSLog(@"Nx Ny Vz : %f %f %f", m_interleavedArray[m_stride*i+3], m_interleavedArray[m_stride*i+4], m_interleavedArray[m_stride*i+4]);
        NSLog(@"Tu Tv : %f %f", ((GLfloat*)[[self.Effect.TexturesUVs objectAtIndex:0] pointerValue])[l++],
              ((GLfloat*)[[self.Effect.TexturesUVs objectAtIndex:0] pointerValue])[l++]);
    }
    
    return;
}

- (void) drawMeshNormalsWithOpenGL11
{
    glColor4f(1, 1, 1, 1);
    glDisable(GL_LIGHTING);
    
    GLfloat *normalsDefinition = (GLfloat *)malloc(m_vertexCount*6*sizeof(GLfloat));
    GLint normalVerticesCount = 2*m_vertexCount;
    
    // for each vertex, add the corresponding vector (and vector + normal) to the array
    for (int currentElement = 0; currentElement < m_vertexCount; currentElement++)
    {
        
        /*
         NSLog(@"Vertex: %f %f %f",
         m_interleavedArray[8*currentElement+0],
         m_interleavedArray[8*currentElement+1],
         m_interleavedArray[8*currentElement+2]);
         
         NSLog(@"Normal: %f %f %f",
         m_interleavedArray[8*currentElement+0] + m_interleavedArray[8*currentElement+3],
         m_interleavedArray[8*currentElement+1] + m_interleavedArray[8*currentElement+4],
         m_interleavedArray[8*currentElement+2] + m_interleavedArray[8*currentElement+5]);
         */
        
        normalsDefinition[6*currentElement + 0] = m_interleavedArray[8*currentElement + 0];
        normalsDefinition[6*currentElement + 1] = m_interleavedArray[8*currentElement + 1];
        normalsDefinition[6*currentElement + 2] = m_interleavedArray[8*currentElement + 2];
        normalsDefinition[6*currentElement + 3] = m_interleavedArray[8*currentElement + 0] + m_interleavedArray[8*currentElement+3];
        normalsDefinition[6*currentElement + 4] = m_interleavedArray[8*currentElement + 1] + m_interleavedArray[8*currentElement+4];
        normalsDefinition[6*currentElement + 5] = m_interleavedArray[8*currentElement + 2] + m_interleavedArray[8*currentElement+5];
    }
    
    glBindBuffer(GL_ARRAY_BUFFER, 0);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);
    glDisableClientState(GL_NORMAL_ARRAY);
    glDisableClientState(GL_TEXTURE_COORD_ARRAY);
    glEnableClientState(GL_VERTEX_ARRAY);
    glVertexPointer(3, GL_FLOAT, 0, normalsDefinition);
    glDrawArrays(GL_LINES, 0, normalVerticesCount);
    glDisableClientState(GL_VERTEX_ARRAY);
    
    free(normalsDefinition);
    glEnable(GL_LIGHTING);
    
    return;
}



@end
