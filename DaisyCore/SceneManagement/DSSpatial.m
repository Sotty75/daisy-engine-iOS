//
//  DSSpatial.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/30/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSSpatial.h"
#import "DSLight.h"
#import "DSCamera_New.h"
#import "DSController.h"

@implementation DSSpatial

@synthesize Parent = m_parent;
@synthesize LocalTransform = m_localTransform;
@synthesize WorldTransform = m_worldTransform;
@synthesize WorldBound = m_WorldBound;
@synthesize WorldIsCurrent = m_WorldIsCurrent;
@synthesize WorldBoundIsCurrent = m_WorldBoundIsCurrent;
@synthesize ForceCull = m_ForceCull;
@synthesize NoCull = m_noCull;
@synthesize Effect = m_effect;
@synthesize GlobalStatesList = m_globalStatesList;
@synthesize GlobalLightsList = m_lightsList;


#pragma mark -
#pragma mark Geometric Updates Methods

// Update Geometry State is the first entry point for the geometric
// update system. The function is both for propagation of transformation from parents
// to childre and propagation of world bounding volumes from children to parents.
- (void) updateGeometryStateWithTime:(double)appTime isInitiator:(BOOL)isInitiator
{
    // The UpdateWorldData recursively gets called on al the tree nodes/geometry
    [self updateWorldDataWithTime:appTime];
    
    // The updateWorldBound will use the bound volumes updated during the upward pass
    [self updateWorldBound];
    
    // If the node is initiator of the update, we propagate the updated bounded world to the parents
    if (isInitiator)
    {
        [self propagateBoundToRoot];
    }
}

// This method is for propagation only of world bounding volumes
// To be used if no transoframtion is occurring but just a change in veritces of a node.
- (void) updateBS
{
    [self updateWorldBound];
    [self propagateBoundToRoot];
}

// Supports the propagation of transformations in the 
// downward pass. To be implemented in the hinerited Node class
- (void) updateWorldDataWithTime:(double)appTime
{
    // Update spatial entity controllers
    [self updateControllersWithTime:appTime];
    
    // Update current effect controllers
    if (m_effect != nil)
        [m_effect updateControllersWithTime:appTime];
    
    // Update attached lights controllers
    if ([m_lightsList count] > 0)
    {
        for (DSLight* light in m_lightsList)
            [light updateControllersWithTime:appTime];
    }
    
    // Update global state controllers
    if ([m_globalStatesList count] > 0)
    {
        for (DSGlobalState* state in m_globalStatesList)
            [state updateControllersWithTime:appTime];
    }
    
    // The WorldIsCurrent flag may be set to YES by the updateControllers method
    // if the controllers are updating the transform by themselves
    if (!self.WorldIsCurrent)
    {
        if (m_parent != nil) 
        {
            [self.WorldTransform product:m_parent.WorldTransform by:self.LocalTransform];
        }
        else
        {
            [self.WorldTransform copyFrom:self.LocalTransform];
        }
    }
}

// To be implemented in the inherited geometry class which 
// includes the definition of the model bound;
- (void) updateWorldBound
{
    return;
}

// Propagates the world bound volume in the upward pass
- (void) propagateBoundToRoot
{
    if (self.Parent != nil)
    {
        [self.Parent updateWorldBound];
        [self.Parent propagateBoundToRoot];
    }
}

#pragma mark -
#pragma mark Global States management methods
- (void) setCurrentGlobalState:(DSGlobalState*)state
{
    if ([m_globalStatesList count] == 0)
    {
        [m_globalStatesList addObject:state];
    }
    else
    {  
        BOOL stateExists = NO;
        
        int counter = 0;

        for (DSGlobalState* currentState in m_globalStatesList)
        {
            if ([currentState getGlobalStateType] == [state getGlobalStateType])
            {
                [m_globalStatesList replaceObjectAtIndex:counter withObject:state];
                stateExists = YES;
                break;
            }
            
            ++counter;
        }
        
        if (!stateExists) 
        {
            [m_globalStatesList addObject:state];
        }
    }
    
    return;
}

- (DSGlobalState*) getCurrentGlobalStateForType:(DSGlobalStateType)type
{
    DSGlobalState* returnedValue = nil;
    
    for (DSGlobalState* currentState in m_globalStatesList)
    {
        if ([currentState getGlobalStateType] == type)
        {
            returnedValue = currentState;
        }
    }
    
    return returnedValue;
    
}

- (void) removeCurrentGlobalStateForType:(DSGlobalStateType)type
{
    if ([m_globalStatesList count] == 0)
    {
        return;
    }
    
    int counter = 0;
    for (DSGlobalState* currentState in m_globalStatesList)
    {
        if ([currentState getGlobalStateType] == type)
        {
            [m_globalStatesList removeObjectAtIndex:counter];                
            break;
        }
        
        ++counter;
    }
    
    return;
}

- (void) removeAllCurrentGlobalStates
{
    [m_globalStatesList removeAllObjects];
    
    return;
}
     
#pragma mark -
#pragma mark Lights Management methods
- (void) setLight:(DSLight*)light
{
    if ([m_lightsList count] == 0)
    {
        [m_lightsList addObject:light];
    }
    else
    {  
        BOOL lightExists = NO;
        
        for (DSLight* currentLight in m_lightsList)
        {
            if (currentLight == light)
            {
               lightExists = YES;
               break;
            }
        }
        
        if (!lightExists) 
        {
            [m_lightsList addObject:light];
        }
    }
    
    return;   
}

- (GLint) getLightQuantity
{
    return [m_lightsList count];
}

- (DSLight*) getLightAtIndex:(GLint)index
{
    DSLight* returnedValue = nil;
    
    if ([m_lightsList count] > index) 
    {
        returnedValue = [m_lightsList objectAtIndex:index];
    }
    
    return returnedValue;   
}

- (void) removeLight:(DSLight*)light
{    
    [m_lightsList removeObject:light];
    return;   
}

- (void) removeAllLights
{
    [m_lightsList removeAllObjects];
}

//...rendering camera
- (void) setEffect:(DSEffect *)effect
{
    // decrease reference to current effect
    if (m_effect != nil)
    {
        if ([m_effect retainCount] > 0)
            [m_effect release];
    }
    
    // bind new effect and increase retains
    m_effect = effect;
    [m_effect retain];
    
    [m_effect updateFromSpatial:self];
}

#pragma mark -
#pragma mark Render State Update Methods

- (void) updateRenderState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack
{
    // ...the initiator is responsible to 
    // allocate and deallocate the stack
    BOOL isInitiator = NO;
    
    if (globalStateStack == nil)
        isInitiator = YES;
    
    if (isInitiator) 
    {
        globalStateStack = [[NSMutableArray alloc] initWithCapacity:DS_GLOBALSTATE_MAXSTATE];
        for (int i = 0; i < DS_GLOBALSTATE_MAXSTATE; ++i)
        {
            [globalStateStack addObject:[[DSStack alloc] init]];
            [[globalStateStack objectAtIndex:i] push:[DSGlobalState getDefaultGlobalStateForType:i]];
        }
        
        // ...stack has no lights initially
        lightStack = [[DSStack alloc] init];
        
        // ...traverse tree to root and push states from root to this node
        [self propagateStateFromRoot:globalStateStack andLightStack:lightStack];
    }
    else
    {
        // ...push states at this node
        [self pushState:globalStateStack andLightStack:lightStack];
    }
    
    // ...propagate the new states to the subtree rooted here or, if geometry, copy states to geometry
    [self applyRenderState:globalStateStack andLightStack:lightStack];
    
    // ...pop states at this node
    [self popState:globalStateStack andLightStack:lightStack];
    
    if (isInitiator)
    {
        // Release memory taken by each state stack
        for (int i = 0; i < DS_GLOBALSTATE_MAXSTATE; ++i)
            [[globalStateStack objectAtIndex:i] release];
            
        // ...release the memory once the up-down traversal has been completed
        [globalStateStack release];
        [lightStack release];
    }
    
    return;
}

- (void) propagateStateFromRoot:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack
{
    // ...traverse to root to allow downward state propagation
    if (m_parent != nil)
    {
        [m_parent propagateStateFromRoot:globalStateStack andLightStack:lightStack];
    }
    
    // ...once the root node is reached, the system performs the push of the states up to the initiator.
    [self pushState:globalStateStack andLightStack:lightStack];
}


// Get the render states and lights from the current node and add to the global state and light stacks
- (void) pushState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack
{
    for (DSGlobalState* state in m_globalStatesList)
    {
        int stateType = [state getGlobalStateType];
        [[globalStateStack objectAtIndex:stateType] push:state];
    }
    
    for (DSLight* light in m_lightsList)
    {
        [lightStack push:light];
    }
    
    return;
}

// While going back in the tree we remove the previously added states through a POP operation
- (void) popState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack
{
    for (DSGlobalState* state in m_globalStatesList)
    {
        int stateType = [state getGlobalStateType];
        [[globalStateStack objectAtIndex:stateType] pop];
    }
    
    for (DSLight* light in m_lightsList)
    {
        [lightStack pop];
    }
}

// The actual implementation is present in the Node and Geometry classes
- (void) applyRenderState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack
{
    return;
}

#pragma mark -
#pragma mark Draw Scene methods
- (void) onDrawWithRenderer:(DSRenderer*)renderer noCullEnabled:(BOOL)noCull
{
    if (self.ForceCull) 
        return;
 
    m_noCull = noCull;
    DSCamera_New *camera = [renderer getCamera];
    int state = (int)[camera getPlaneState];
    
    // Performs the test comparing the WorldBound to the view frustum
    if (noCull || (![camera isBoundCulled:self.WorldBound])) 
    {
        [self drawWithRenderer:renderer noCullEnabled:noCull];
    }
    
    [camera setPlaneState:state];
    
}

- (void) drawWithRenderer:(DSRenderer*)renderer noCullEnabled:(BOOL)noCull
{
    return;
}

#pragma mark -
#pragma mark Draw Scene methods
- (void) onCacheWithRenderer:(DSRenderer*)renderer
{
    [self cacheWithRenderer:renderer];
}

- (void) cacheWithRenderer:(DSRenderer*)renderer
{
    return;
}


#pragma mark -
#pragma mark Initialization Methods

- (id) init
{
    if (self = [super init])
    {
        m_parent = NULL;
        m_effect = NULL;
        m_noCull = NO;
        
        m_localTransform = [[DSTransform alloc] initWithIdentityMatrix];
        m_worldTransform = [[DSTransform alloc] initWithIdentityMatrix];
        m_WorldBound = [[DSSphereBoundingVolume alloc] init];

        m_globalStatesList = [[NSMutableArray alloc] initWithCapacity:0];
        m_lightsList = [[NSMutableArray alloc] initWithCapacity:0];
    }
    
    return self;
}

- (void) dealloc
{
    [m_localTransform release];
    [m_worldTransform release];
    [m_WorldBound release];
    [m_globalStatesList release];
    [m_lightsList release];
    
    [super dealloc];

}

@end
