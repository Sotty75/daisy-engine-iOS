//
//  DSNode.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/30/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSNode.h"

@implementation DSNode

#pragma mark -
#pragma mark Accessors

- (int) getQuantity
{
    return [m_children count];
}

- (int) getUsed
{
    return m_usedSlots;
}

#pragma mark - 
#pragma mark 

- (void) updateWorldDataWithTime:(double)appTime
{
    [super updateWorldDataWithTime:appTime];
    
    for (int i = 0; i < [m_children count]; i++)
    {   
        DSSpatial* child = (DSSpatial*)[m_children objectAtIndex:i];
        if (child != nil)   
            [child updateGeometryStateWithTime:appTime isInitiator:NO];
    }        
}

- (void) updateWorldBound
{
    if (!self.WorldBoundIsCurrent)
    {
        bool foundFirstBound = NO;
        for (int i = 0; i < [m_children count]; ++i)
        {
            DSSpatial *child = (DSSpatial*)[m_children objectAtIndex:i];
            
            if (child != nil)
            {
                if (foundFirstBound)
                {
                    // Merge current world bound with child world bound
                    [self.WorldBound growToContain:child.WorldBound];
                }
                else
                {
                    // Set world bound to first nonnul child
                    foundFirstBound = YES;
                    [self.WorldBound copyFrom:child.WorldBound];
                }
            }
        }
    }
}

#pragma mark -
#pragma mark Hierarchy Management Methods

// Searches the pointer array for the first available empty slot
// and stores the child pointer in it. If no such slot exists, the child
// pointer is stored at the end of the array
- (int) attachChild:(DSSpatial*)child
{
    //...set the parent field of the child element
    [child setParent:self];
    
    //...get the index of the first nil slot
    int firstNullSlotIndex = -1;
    for (int i = 0; i < [m_children count]; i++)
    {
        if ([m_children objectAtIndex:i] == nil)
        {
            firstNullSlotIndex = i;
            break;
        }
    }
    
    int childIndex;
    
    //...if there are empty slots use them, otherwise add a new child to the end of the array
    if (firstNullSlotIndex != -1)
    {
        [m_children replaceObjectAtIndex:firstNullSlotIndex withObject:child];
        childIndex = firstNullSlotIndex;
    }
    else 
    {
        //...increase the counter of used slots
        m_usedSlots++;

        [m_children addObject:child];
        childIndex = [m_children count] - 1;
    }
    
    return childIndex;
}

/// Detach the child node from 
/// the collection of children nodes
- (int) detachChild:(DSSpatial*)child
{
    //...clear the parent setting of the child node
    [child setParent:nil];
    
    //...find the slot containing the referenced child node
    int childIndex = -1;
    for (int i = 0; i < [m_children count]; i++)
    {
        if ([m_children objectAtIndex:i] == child)
        {
            childIndex = i;
            [m_children replaceObjectAtIndex:childIndex withObject:nil];

            //...update the number of used slots
            m_usedSlots--;
            break;
        }
    }
    
    
    
    return childIndex;
}

/// Detach the child node at the specified index
- (DSSpatial*) detachChildAtIndex:(int)i
{
    DSSpatial *replacedNode = nil;
    
    if (i < [m_children count])
    {
        //...get a refreence to the detached node
        replacedNode = [m_children objectAtIndex:i];

        //...update the parent of the removed child node to nil
        [replacedNode setParent:nil];
        
        //...detach the node
        [m_children replaceObjectAtIndex:i withObject:nil];
        
        //...update the number of used slots
        m_usedSlots--;
    }
    
    return replacedNode;
}

/// Set the child node in the desired position.
/// The method returns the replaced node.
- (DSSpatial*) setChild:(DSSpatial*)child atIndex:(int)i
{
    //...gets a reference to the detached node, to be returned later on
    DSSpatial* replacedNode = [m_children objectAtIndex:i];
    
    //...update the parent of the removed child node to nil
    [replacedNode setParent:nil];

    //...update the parent of the new child node to nil
    [replacedNode setParent:self];

    //...replaces the old node with tne new child
    [m_children replaceObjectAtIndex:i withObject:child];
    
    //...update the used slots
    if (replacedNode == nil)
        m_usedSlots++;
    
    return replacedNode;
}

/// Returns the child node located at the specified
/// index.
- (DSSpatial*) getChildAtIndex:(int)i
{
    DSSpatial *node = nil;

    //...get a refreence to the node to return
    if (i < [m_children count])
        node = [m_children objectAtIndex:i];

    return node;
}

- (void) dumpNodes
{   
    NSLog(@"Number of occupied slots: %d", m_usedSlots);
    
    int index = 0;
    
    for (DSSpatial* node in m_children)
    {
        if (node == nil) 
            NSLog(@"%d(nil)", index);
        else
            NSLog(@"%d", index);
        
        ++index;
    }
}

#pragma mark -
#pragma mark Render State Update Methods
- (void) applyRenderState:(NSMutableArray*)globalStateStack andLightStack:(DSStack*)lightStack
{
    for (DSSpatial *child in m_children)    
    {
        if (child != nil)
        {
            [child updateRenderState:globalStateStack andLightStack:lightStack];
        }
    }
}

#pragma mark - 
#pragma mark Draw Scene Methods
- (void) drawWithRenderer:(DSRenderer*)renderer noCullEnabled:(BOOL)noCull
{
    if (self.Effect == nil)
    {
        for (DSSpatial *child in m_children)    
        {
            if (child != nil)
            {
                [child onDrawWithRenderer:renderer noCullEnabled:noCull];
            }
        }
    }
    else
    {
        // A global effect might require multipass rendering, so
        // the node must be passed to the renderer for special
        // handling
        [renderer drawNode:self];
    }
}

#pragma mark -
#pragma mark Cache Scene Methods
- (void) cacheWithRenderer:(DSRenderer*)renderer
{
    // if a global effect is attached to the node, we must add it to the list of effects
    // to be managed by the renderer
    if (self.Effect != nil)
        [renderer cacheEffect:self.Effect];
    
    for (DSSpatial *child in m_children)
    {        
        if (child != nil)
        {
            [child onCacheWithRenderer:renderer];
        }
    }

    // once we are done with this node, the effect is removed by the renderers list
    if (self.Effect != nil)
        [renderer removeEffectFromCache];
    
    return;
}

#pragma mark -
#pragma mark initalization methods

/// Initialize with a predefined size collection
/// of nodes.
- (id) initWithSize:(int)size
{
    if (self = [super init])
    {
        m_children = [[NSMutableArray alloc] initWithCapacity:size];
        
        for (int i = 0; i < [m_children count]; ++i)
            [m_children replaceObjectAtIndex:i withObject:nil];
        
        m_usedSlots = 0;
    }
    
    return self;
}

- (id) init
{
    if (self = [super init])
    {
        m_children = [[NSMutableArray alloc] initWithCapacity:0];
        m_usedSlots = 0;
    }
    
    return self;

}

- (void) dealloc
{
    [m_children release];
    [super dealloc];
}
@end
