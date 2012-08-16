//
//  DSGeometry_New.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSGeometry_New.h"

@implementation DSGeometry_New

@synthesize ModelBound = m_modelBound;
@synthesize States = m_states;
@synthesize Lights = m_lights;
@synthesize GeometryType = m_geometryType;
@synthesize GeometryFormat = m_geometryFormat;
@synthesize IndexesArray = m_indexesArray;
@synthesize InterleavedArray = m_interleavedArray;
@synthesize IndexesArraySize = m_indexesArraySize;
@synthesize InterleavedArraySize = m_interleavedArraySize;
@synthesize ElementsCount = m_elementsCount;
@synthesize IsCashingEnabled = m_isCachingEnabled;

#pragma mark -
#pragma mark Initialization Methods

- (id) init
{
    if (self = [super init])
    {
        self.GeometryType = DS_GEOMETRYTYPE_POLYPOINT;
        self.GeometryFormat = DS_GEOMETRYFORMAT_V;
        self.IndexesArray = NULL;
        self.InterleavedArray = NULL;
        self.IndexesArraySize = 0;
        self.InterleavedArraySize = 0;
        self.ElementsCount = 0;
        self.ModelBound = [[DSSphereBoundingVolume alloc] initWithCenter:GLKVector3Make(0, 0, 0) andRadius:1];

        //...initialize model level render states array, using during the draw method
        self.States = [[NSMutableArray alloc] initWithCapacity:DS_GLOBALSTATE_MAXSTATE];
        for (int i = 0; i < DS_GLOBALSTATE_MAXSTATE; ++i)
            [self.States addObject:[[[DSGlobalState alloc] init] autorelease]];
        
        //...initialize the lights attached to this node
        self.Lights = [[NSMutableArray alloc] init];
    }
    
    return self;
}

// Used to fill a non-indexed array of vertices
- (id) initWithArray:(GLfloat*)array elementsCount:(GLuint)elmCount usingGeometryFormat:(DSGeometryFormat)format usingGeometryType:(DSGeometryType)type
{
    
    
    if (self = [super init])
    {
        self.GeometryType = type;
        self.GeometryFormat = format;
        
        GLushort floatsPerElement;
        
        switch (format)
        {
            case DS_GEOMETRYFORMAT_V:
                floatsPerElement = 3;
                break;
            case DS_GEOMETRYFORMAT_VN:
                floatsPerElement = 6;
                break;
            case DS_GEOMETRYFORMAT_VT:
                floatsPerElement = 5;
                break;
            case DS_GEOMETRYFORMAT_VNT:
                floatsPerElement = 8;
                break;
            default:
                floatsPerElement = 0;
                break;
        }
        
        self.InterleavedArraySize = floatsPerElement * elmCount;
        self.ElementsCount = elmCount;
        
        // Populate the vertices array
        self.InterleavedArray = (GLfloat*)malloc(self.InterleavedArraySize * sizeof(GLfloat));
        memcpy(self.InterleavedArray, array, self.InterleavedArraySize * sizeof(GLfloat));
        
        self.IndexesArray = NULL;
        self.IndexesArraySize = 0;

        //...initialize model level render states array, using during the draw method
        self.States = [[NSMutableArray alloc] initWithCapacity:DS_GLOBALSTATE_MAXSTATE];
        for (int i = 0; i < DS_GLOBALSTATE_MAXSTATE; ++i)
            [self.States addObject:[[[DSGlobalState alloc] init] autorelease]];
        
        //...initialize the lights attached to this node
        self.Lights = [[NSMutableArray alloc] init];

        self.ModelBound = [[DSSphereBoundingVolume alloc] initWithCenter:GLKVector3Make(0, 0, 0) andRadius:1];
        [self.ModelBound computeFromData:self.InterleavedArray withElementsCount:self.ElementsCount usingFormat:self.GeometryFormat];
    }
    
    return self;
}

- (id) initWithArray:(GLfloat *)array withIndexes:(GLuint*)indexes elementsCount:(GLuint)elmCount indexesCount:(GLuint)idxCount usingGeometryFormat:(DSGeometryFormat)format usingGeometryType:(DSGeometryType)type
{
    if (self = [super init])
    {
        self.GeometryType = type;
        self.GeometryFormat = format;
        
        GLushort floatsPerElement;
        
        switch (format)
        {
            case DS_GEOMETRYFORMAT_V:
                floatsPerElement = 3;
                break;
            case DS_GEOMETRYFORMAT_VN:
                floatsPerElement = 6;
                break;
            case DS_GEOMETRYFORMAT_VT:
                floatsPerElement = 5;
                break;
            case DS_GEOMETRYFORMAT_VNT:
                floatsPerElement = 8;
                break;
            default:
                floatsPerElement = 0;
                break;
        }
        
        self.InterleavedArraySize = floatsPerElement * elmCount;
        self.IndexesArraySize = idxCount;
        self.ElementsCount = elmCount;
        
        // Populate the vertices array
        self.InterleavedArray = (GLfloat*)malloc(self.InterleavedArraySize * sizeof(GLfloat));
        memcpy(self.InterleavedArray, array, self.InterleavedArraySize * sizeof(GLfloat));

        // Populate the indexes array
        self.IndexesArray = (GLuint*)malloc(self.IndexesArraySize * sizeof(GLuint));
        memcpy(self.IndexesArray, indexes, self.IndexesArraySize * sizeof(GLuint));
        
        
        //...initialize model level render states array, using during the draw method
        self.States = [[NSMutableArray alloc] initWithCapacity:DS_GLOBALSTATE_MAXSTATE];
        for (int i = 0; i < DS_GLOBALSTATE_MAXSTATE; ++i)
            [self.States addObject:[[[DSGlobalState alloc] init] autorelease]];
        
        //...initialize the lights attached to this node
        self.Lights = [[NSMutableArray alloc] init];
        
        self.ModelBound = [[DSSphereBoundingVolume alloc] initWithCenter:GLKVector3Make(0, 0, 0) andRadius:1];
        [self.ModelBound computeFromData:self.InterleavedArray withElementsCount:self.ElementsCount usingFormat:self.GeometryFormat];
    }
    
    return self;
}

- (void) dealloc
{
    [m_modelBound release];
    [m_states release];
    [m_lights release];
    
    [super dealloc];
}

#pragma mark -
#pragma mark Geometry Updates Methods

- (void) updateMS
{
    [self updateModelBound];
    [self updateModelNormals];
}

// Computes a model bounding volume from
// a collection of vertices using the compute from data method
- (void) updateModelBound
{
    if (self.InterleavedArray != NULL)
    {
        [self.ModelBound computeFromData:self.InterleavedArray withElementsCount:self.ElementsCount usingFormat:self.GeometryFormat];
    }
    
    return;
}


// Update the model normals, the actual implementation is responsibility of
// the derived classes (for example trimesh)
- (void) updateModelNormals
{
    return;
}

#pragma mark - 
#pragma mark Spatial Methods

// Update the world bound from the model bound applying the current world transoform
- (void) updateWorldBound
{
    [self.ModelBound transformBy:self.WorldTransform toVolume:&m_WorldBound];
    
    return;
}

#pragma mark - 
#pragma mark Draw Scene Methods
- (void) drawWithRenderer:(DSRenderer*)renderer noCullEnabled:(BOOL)noCull
{
    [renderer drawGeometry:self];
}


#pragma mark -
#pragma mark Render State Update Methods
- (void) applyRenderState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack
{
    //...update the geometry state
    for (int i = 0; i < DS_GLOBALSTATE_MAXSTATE; ++i)
    {
        //...state
        DSGlobalState *currentState = [[globalStateStack objectAtIndex:i] getTop];
        [m_states replaceObjectAtIndex:currentState.getGlobalStateType withObject:currentState];
    }
    
    //...clear previous light status
    [m_lights removeAllObjects];
    
    //...regenerate lights
    for (DSLight_New *currentLight in lightStack.Array)
    {
        [m_lights addObject:currentLight];
    }
    
}


@end
