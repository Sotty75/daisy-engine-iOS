//
//  DSMeshReader.m
//  PGCourseEditor
//
//  Created by Luca Paolo Sotgiu on 12/26/11.
//  Copyright (c) 2011 Sotty Systems. All rights reserved.
//

#import "DSMeshReader.h"
#define TEXTURE_LOAD_ERROR 0

@implementation DSMeshReader

@synthesize m_fileName;

- (id) init
{
    self = [super init];
    
    if (self != nil)
    {
        m_isTextured = NO;
        
        m_vertexArray = nil;
        m_vertexNormalArray = nil;
        m_vertexTextureArray = nil;
        m_elementIndexesArray  = nil;
        m_interleavedArray = nil;
    }
    
    return self;
}


// This method parses the OBJ file and generates a DSMesh object
// if vertex indexing is enabled then we have a normal per each shared vertex,
// otherwise the list of vertices is expanded. Reference to:
// http://www.gamedev.net/topic/584810-need-help-with-vertex-normal-arrays-when-using-glvertexpointer-gldrawelements/

- (DSMeshSurface *) CreateMeshFromObj:(NSString *)filename
{
    //...setup the vertex indexing mode
    m_nextIndex = 0;
    m_maxIndex = 0;
    
    //...create an empty mesh object
    DSMeshSurface *newMesh = [[[DSMeshSurface alloc] initWithName:filename] autorelease];
    
    // Init the arrays used to fill the DSMesh object data
    m_vertexArray = [[NSMutableArray alloc] init];
    m_vertexTextureArray = [[NSMutableArray alloc] init];
    m_vertexNormalArray = [[NSMutableArray alloc] init];
    m_elementIndexesArray = [[NSMutableArray alloc] init];
    
    // ...the element index is used as a temporary struct
    // to process the different indexes of a single vertex and build
    // just an individual index
    NSString *path = [[NSBundle mainBundle] pathForResource:filename ofType:@"obj"];
    NSString *materialPath = [[NSBundle mainBundle] pathForResource:filename ofType:@"mtl"];
    NSFileManager *manager = [NSFileManager defaultManager];
    
    if ([manager fileExistsAtPath:materialPath])
    {
        
        // ...data structure used to store
        // an in-memory representation of the file
        // and of each line of the file
        NSError *error;
        NSString *inputFile;
        NSArray *lines;
        NSMutableArray *lineElements = nil;
        
        // ... file is read and stored in memory in an array of lines
        NSCharacterSet *whiteSpaceCharset = [NSCharacterSet characterSetWithCharactersInString:@" "];
        inputFile = [NSString stringWithContentsOfFile:materialPath encoding:NSUTF8StringEncoding error:&error];
        lines = [inputFile componentsSeparatedByString:@"\n"];
        
        //...now we process the lines one-by-one
        for (int i = 0; i < [lines count]; ++i)
        {
            lineElements = (NSMutableArray *)[[lines objectAtIndex:i] componentsSeparatedByString:@" "];
            
            if ([lineElements count] > 1)
            {
                for (int currentElement = 0; currentElement < [lineElements count]; currentElement++)
                {
                    NSString *trimmedElement = [[lineElements objectAtIndex:currentElement] stringByTrimmingCharactersInSet:whiteSpaceCharset];
                    [lineElements replaceObjectAtIndex:currentElement withObject:trimmedElement];
                }
                
                if ([[lineElements objectAtIndex:0] isEqualToString:@"map_Kd"])
                {
                    NSMutableArray *fileNameElements = (NSMutableArray *)[[lineElements objectAtIndex:1] componentsSeparatedByString:@"."];
                    
                    DS_TEXTURE_FILE_FORMAT textFormat = DS_FORMAT_UNKNOWN;
                    
                    if ([[[fileNameElements objectAtIndex:1] uppercaseString] isEqualToString:@"PNG"])
                    {
                        textFormat = DS_FORMAT_PNG;
                    }
                    else if ([[[fileNameElements objectAtIndex:1] uppercaseString] isEqualToString:@"PVR"])
                    {
                        textFormat = DS_FORMAT_PVR;
                    }
                    else
                    {
                        NSLog(@"ERROR: Loaded Texture is in an unrecognised format");
                    }
                    
                    [newMesh setTextureName:[fileNameElements objectAtIndex:0] withFormat:textFormat];
                    
                    break;
                }
            }
            
            [lineElements removeAllObjects];
        }
    }
    
    if ([manager fileExistsAtPath:path])
    {
        ObjLineType lineType;
        
        // ...data structure used to store
        // an in-memory representation of the file
        // and of each line of the file
        NSError *error;
        NSString *inputFile;
        NSArray *lines;
        
        // ... file is read and stored in memory in an array of lines
        NSCharacterSet *whiteSpaceCharset = [NSCharacterSet characterSetWithCharactersInString:@" "];
        inputFile = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:&error];
        lines = [inputFile componentsSeparatedByString:@"\n"];
        NSMutableArray *lineElements = nil;
        
        //...now we process the lines one-by-one
        for (int i = 0; i < [lines count]; ++i)
        {
            //...reset the line type to undefined
            lineType = LT_UNDEFINED;
            
            //...parsing the line, we take elements separated by a whitespace
            //as a result we get an array of elements
            lineElements = [NSMutableArray arrayWithArray:[[lines objectAtIndex:i] componentsSeparatedByString:@" "]];
            
            //...evaluate the first line element to determine the line type
            if ([lineElements count] > 1)
            {
                
                //...trim the line elements
                for (int currentElement = 0; currentElement < [lineElements count]; currentElement++)
                {
                    NSString *trimmedElement = [[lineElements objectAtIndex:currentElement] stringByTrimmingCharactersInSet:whiteSpaceCharset];
                    [lineElements replaceObjectAtIndex:currentElement withObject:trimmedElement];
                }
                
                if ([[lineElements objectAtIndex:0] isEqualToString:@"v"])
                    lineType = LT_VERTEX;
                else if ([[lineElements objectAtIndex:0] isEqualToString:@"vt"])
                    lineType = LT_VERTEX_TEXTURE;
                else if ([[lineElements objectAtIndex:0] isEqualToString:@"vn"])
                    lineType = LT_VERTEX_NORMAL;
                else if ([[lineElements objectAtIndex:0] isEqualToString:@"f"])
                    lineType = LT_FACE;
            }
            
            // ...depending o the type of line
            // we populate the corresponding array
            switch (lineType)
            {
                case LT_VERTEX:
                {
                    [m_vertexArray addObject:[lineElements objectAtIndex:1]];
                    [m_vertexArray addObject:[lineElements objectAtIndex:2]];
                    [m_vertexArray addObject:[lineElements objectAtIndex:3]];
                    break;
                }
                case LT_VERTEX_TEXTURE:
                {
                    [m_vertexTextureArray addObject:[lineElements objectAtIndex:1]];
                    [m_vertexTextureArray addObject:[lineElements objectAtIndex:2]];
                    break;
                }
                case LT_VERTEX_NORMAL:
                {
                    [m_vertexNormalArray addObject:[lineElements objectAtIndex:1]];
                    [m_vertexNormalArray addObject:[lineElements objectAtIndex:2]];
                    [m_vertexNormalArray addObject:[lineElements objectAtIndex:3]];
                    break;
                }
                case LT_FACE:
                {
                    NSMutableArray *elementIndexes = nil;
                    
                    // ...indexes (v,n,t) of the first vertex of the triangle
                    elementIndexes = (NSMutableArray *)[[lineElements objectAtIndex:1] componentsSeparatedByString:@"/"];
                    [self updateElementIndexesArray:elementIndexes];
                    
                    // ...indexes (v,n,t) of the second vertex of the triangle
                    elementIndexes = (NSMutableArray *)[[lineElements objectAtIndex:2] componentsSeparatedByString:@"/"];
                    [self updateElementIndexesArray:elementIndexes];
                    
                    // ...indexes (v,n,t) of the third vertex of the triangle
                    elementIndexes = (NSMutableArray *)[[lineElements objectAtIndex:3] componentsSeparatedByString:@"/"];
                    [self updateElementIndexesArray:elementIndexes];
                    
                    [elementIndexes removeAllObjects];
                    
                    break;
                }
                default:
                {
                    break;
                }
                    
            }
            

        }
        
        if (lineElements != nil)
            [lineElements removeAllObjects];
    }
    
    
    // check if another element like this one exists, if so, reuse it
    for (int i = 0; i  < [m_elementIndexesArray count]; ++i)
    {
        ElementIndex element;
        [[m_elementIndexesArray objectAtIndex:i] getValue:&element];
    }
    
    m_interleavedArray = [[NSMutableArray alloc] initWithCapacity:8*(m_maxIndex+1)];
    
    // NSLog(@"Array Size: %d", 8*(m_maxIndex+1));
    
    for (int i = 0; i  < [m_elementIndexesArray count]; ++i)
    {
        ElementIndex currentElement;
        [[m_elementIndexesArray objectAtIndex:i] getValue:&currentElement];
        
        if (currentElement.occurrence == 0)
        {
            
            [m_interleavedArray insertObject:[m_vertexArray objectAtIndex:3*currentElement.vertexIndex+0] atIndex:8*currentElement.mainIndex+0];
            [m_interleavedArray insertObject:[m_vertexArray objectAtIndex:3*currentElement.vertexIndex+1] atIndex:8*currentElement.mainIndex+1];
            [m_interleavedArray insertObject:[m_vertexArray objectAtIndex:3*currentElement.vertexIndex+2] atIndex:8*currentElement.mainIndex+2];
            [m_interleavedArray insertObject:[m_vertexNormalArray objectAtIndex:3*currentElement.normalIndex+0] atIndex:8*currentElement.mainIndex+3];
            [m_interleavedArray insertObject:[m_vertexNormalArray objectAtIndex:3*currentElement.normalIndex+1] atIndex:8*currentElement.mainIndex+4];
            [m_interleavedArray insertObject:[m_vertexNormalArray objectAtIndex:3*currentElement.normalIndex+2] atIndex:8*currentElement.mainIndex+5];
            [m_interleavedArray insertObject:[m_vertexTextureArray objectAtIndex:2*currentElement.textureIndex+0] atIndex:8*currentElement.mainIndex+6];
            [m_interleavedArray insertObject:[m_vertexTextureArray objectAtIndex:2*currentElement.textureIndex+1] atIndex:8*currentElement.mainIndex+7];
        }
    }
    
    [self calculateNormals];
    
    /*
    for (int i = 0; i  < [m_elementIndexesArray count]; i++)
    {
        ElementIndex element;
        [[m_elementIndexesArray objectAtIndex:i] getValue:&element];
        
        // Log Vertices
        int TextureIndex = element.mainIndex;
        
        NSLog(@"Vt: %@ %@", [m_interleavedArray objectAtIndex:8*TextureIndex+6],
              [m_interleavedArray objectAtIndex:8*TextureIndex+7]);
    }
    */
    
    //...C-style arrays creation
    GLuint cStyleIndexesArray[[m_elementIndexesArray count]];
    GLfloat cStyleInterleavedArray[[m_interleavedArray count]];
    
    for (int i = 0; i < [m_elementIndexesArray count]; i++)
    {
        ElementIndex currentElement;
        [[m_elementIndexesArray objectAtIndex:i] getValue:&currentElement];
        
        cStyleIndexesArray[i] = (GLint)currentElement.mainIndex;
    }
    
    for (int i = 0; i < [m_interleavedArray count]; i++)
    {
        cStyleInterleavedArray[i] = (GLfloat)[[m_interleavedArray objectAtIndex:i] floatValue];
    }
    
    
    [newMesh setIndexesArrayWithArray:cStyleIndexesArray withSize:(GLuint)[m_elementIndexesArray count]];
    [newMesh setInterleavedArrayWithArray:cStyleInterleavedArray withSize:(GLuint)[m_interleavedArray count]];
    
    [m_vertexArray release];
    [m_vertexTextureArray release];
    [m_vertexNormalArray release];
    [m_elementIndexesArray release];
    [m_interleavedArray release];
    
    return newMesh;
}

- (void) updateElementIndexesArray:(NSMutableArray*)elementIndexes
{
    NSValue *currentElementObject = nil;
    GLboolean indexExists = NO;
    
    //...reset the currentElement structure
    ElementIndex currentElement;
    currentElement.vertexIndex = -1;
    currentElement.textureIndex = -1;
    currentElement.normalIndex = -1;
    currentElement.mainIndex = -1;
    currentElement.occurrence = 0;
    
    currentElement.vertexIndex = [[elementIndexes objectAtIndex:0] intValue] - 1;
    currentElement.textureIndex = [[elementIndexes objectAtIndex:1] intValue] - 1;
    currentElement.normalIndex = [[elementIndexes objectAtIndex:2] intValue] - 1;
    
    // check if another element like this one exists, if so, reuse it
    for (int i = 0; i  < [m_elementIndexesArray count]; ++i)
    {
        ElementIndex element;
        [[m_elementIndexesArray objectAtIndex:i] getValue:&element];
        
        if (element.vertexIndex == currentElement.vertexIndex &&
            element.normalIndex == currentElement.normalIndex &&
            element.textureIndex == currentElement.textureIndex)
        {
            indexExists = YES;
            currentElement.mainIndex = element.mainIndex;
            currentElement.occurrence++;
            break;
        }
    }
    
    if (!indexExists)
        currentElement.mainIndex = m_nextIndex++;
    
    if (currentElement.mainIndex > m_maxIndex)
        m_maxIndex = currentElement.mainIndex;
    
    // add the current element to the element indexes array
    currentElementObject = [NSValue value:&currentElement withObjCType:@encode(ElementIndex)];
    [m_elementIndexesArray addObject:currentElementObject];
    
}

- (void) calculateNormals
{
    
    // ...we scan the elements list to triangle by triangle, if the
    // normal index is in the current triangle, we calculate the surface normal and add it to the average normal
    
    //...evaluate each normal components for each element
    for (int i = 0; i < [m_elementIndexesArray count]; i++)
    {
        GLKVector3 newVertexNormal;
        
        newVertexNormal.x = 0;
        newVertexNormal.y = 0;
        newVertexNormal.z = 0;
        
        // enumerate the triangles containing our vertex
        ElementIndex pivotElement;
        [[m_elementIndexesArray objectAtIndex:i] getValue:&pivotElement];
        
        GLuint currentVertexIndex = pivotElement.vertexIndex;
        // NSLog(@"Processing Vertex: %d: ", currentVertexIndex);
        
        // rescan all faces, if the face contains our vertex, process it
        for (int j = 0; j < [m_elementIndexesArray count]; j = j+3)
        {
            ElementIndex v1_Element;
            ElementIndex v2_Element;
            ElementIndex v3_Element;
            
            [[m_elementIndexesArray objectAtIndex:j] getValue:&v1_Element];
            [[m_elementIndexesArray objectAtIndex:j+1] getValue:&v2_Element];
            [[m_elementIndexesArray objectAtIndex:j+2] getValue:&v3_Element];
            
            if (v1_Element.vertexIndex == currentVertexIndex ||
                v2_Element.vertexIndex == currentVertexIndex ||
                v3_Element.vertexIndex == currentVertexIndex)
            {
                
                GLKVector3 v1, v2, v3;   // triangle vertices
                v1.x = [[m_vertexArray objectAtIndex:(3*v1_Element.vertexIndex + 0)] floatValue];
                v1.y = [[m_vertexArray objectAtIndex:(3*v1_Element.vertexIndex + 1)] floatValue];
                v1.z = [[m_vertexArray objectAtIndex:(3*v1_Element.vertexIndex + 2)] floatValue];
                
                v2.x = [[m_vertexArray objectAtIndex:(3*v2_Element.vertexIndex + 0)] floatValue];
                v2.y = [[m_vertexArray objectAtIndex:(3*v2_Element.vertexIndex + 1)] floatValue];
                v2.z = [[m_vertexArray objectAtIndex:(3*v2_Element.vertexIndex + 2)] floatValue];
                
                v3.x = [[m_vertexArray objectAtIndex:(3*v3_Element.vertexIndex + 0)] floatValue];
                v3.y = [[m_vertexArray objectAtIndex:(3*v3_Element.vertexIndex + 1)] floatValue];
                v3.z = [[m_vertexArray objectAtIndex:(3*v3_Element.vertexIndex + 2)] floatValue];
                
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
        
        GLuint normalIndex = pivotElement.mainIndex;
        NSString *NormalX = [[NSString alloc] initWithFormat:@"%f", newVertexNormal.x ];
        NSString *NormalY = [[NSString alloc] initWithFormat:@"%f", newVertexNormal.y ];
        NSString *NormalZ = [[NSString alloc] initWithFormat:@"%f", newVertexNormal.z ];
        
        [m_interleavedArray replaceObjectAtIndex:(8*normalIndex+3) withObject:NormalX];
        [m_interleavedArray replaceObjectAtIndex:(8*normalIndex+4) withObject:NormalY];
        [m_interleavedArray replaceObjectAtIndex:(8*normalIndex+5) withObject:NormalZ];
        
        [NormalX release];
        [NormalY release];
        [NormalZ release];
    }
    
    return;
}


@end
