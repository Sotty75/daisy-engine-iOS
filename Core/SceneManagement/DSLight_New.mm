//
//  DSLight_New.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSLight_New.h"


@implementation DSLight_New

@synthesize On = m_on;
@synthesize Attenuate = m_attenuate;
@synthesize LightAmbient = m_lightAmbient;
@synthesize LightDiffuse = m_lightDiffuse;
@synthesize LightSpecular = m_lightSpecular;
@synthesize LightIntensity = m_lightIntensity;
@synthesize LightConstantAttenuation = m_lightConstantAttenuation;
@synthesize LightLinearAttenuation = m_lightLinearAttenuation;
@synthesize LightQuadraticAttenuation = m_lightQuadraticAttenuation;
@synthesize LightSpotExponent = m_lightSpotExponent;
@synthesize LightSpotCutoff = m_lightSpotCutoff;
@synthesize LightType = m_lightType;

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init]) 
    {
        self.LightType = m_lightType;
        self.On = YES;
        self.Attenuate = NO;
        self.LightAmbient = GLKVector4Make(0, 0, 0, 1);
        self.LightDiffuse = GLKVector4Make(0, 0, 0, 1);
        self.LightSpecular = GLKVector4Make(0, 0, 0, 1);
        self.LightIntensity = 1;
        self.LightConstantAttenuation = 1;
        self.LightLinearAttenuation = 0;
        self.LightQuadraticAttenuation = 0;
        
        self.LightSpotExponent = 0;
        self.LightSpotCutoff = 0;
        
    }
    
    return self;
}

#pragma mark -
#pragma mark Instance Methods
//...light Spatial Methods
- (void) setFrameLocation:(GLKVector3)location 
                direction:(GLKVector3)DVector 
                       up:(GLKVector3)UVector 
                    right:(GLKVector3)RVector
{

    self.LocalTransform.Translate = location;
    self.LocalTransform.Rotate = GLKMatrix3MakeWithColumns(GLKVector3Normalize(DVector),
                                                           GLKVector3Normalize(UVector),
                                                           GLKVector3Normalize(RVector));
}

- (void) setFrameLocation:(GLKVector3)location 
                 withAxes:(GLKMatrix3)axes
{
    self.LocalTransform.Translate = location;
    self.LocalTransform.Rotate = axes;
}

- (void) setLocation:(GLKVector3)location
{
    self.LocalTransform.Translate = location;
}

- (void) setAxesDirection:(GLKVector3)DVector      
                       up:(GLKVector3)UVector 
                    right:(GLKVector3)RVector
{
    self.LocalTransform.Rotate = GLKMatrix3MakeWithColumns(GLKVector3Normalize(DVector),
                                                           GLKVector3Normalize(UVector), 
                                                           GLKVector3Normalize(RVector));
}

- (void) setAxes:(GLKMatrix3)axes
{
    self.LocalTransform.Rotate = axes;
}

- (GLKVector3) getLocation
{
    return self.LocalTransform.Translate;
}

- (GLKVector3) getDirectionVector
{
    return GLKVector3Make(self.LocalTransform.Rotate.m00, self.LocalTransform.Rotate.m10, self.LocalTransform.Rotate.m20); 
}

- (GLKVector3) getUpVector
{
    return GLKVector3Make(self.LocalTransform.Rotate.m01, self.LocalTransform.Rotate.m11, self.LocalTransform.Rotate.m21);
}

- (GLKVector3) getRightVector
{
    return GLKVector3Make(self.LocalTransform.Rotate.m02, self.LocalTransform.Rotate.m12, self.LocalTransform.Rotate.m22);
}

//...methods for directional lights
- (void) setDirection:(GLKVector3)direction
{
    GLKVector3 E0 = GLKVector3Make(1, 0, 0);
    GLKVector3 E1 = GLKVector3Make(0, 1, 0);
    
    GLKVector3 DVector = GLKVector3Make(0, 0, 0);
    if (direction.x != 0 || direction.y != 0 || direction.z != 0)
       DVector = GLKVector3Normalize(direction);

    //...we use the canonical basis vector to get any vector which is normal to the direction.
    //... if directioni is close to E0 let's use E1
    GLKVector3 UVector;
    if (GLKVector3DotProduct(DVector, E0) <= 0.9)
        UVector = GLKVector3CrossProduct(DVector, E0);
    else 
        UVector = GLKVector3CrossProduct(DVector, E1);
    
    GLKVector3 RVector = GLKVector3CrossProduct(DVector, UVector);

    self.LocalTransform.Rotate = GLKMatrix3MakeWithColumns(GLKVector3Normalize(DVector),
                                                           GLKVector3Normalize(UVector), 
                                                           GLKVector3Normalize(RVector));
}

//...light frame (world cooirdinates)
- (GLKVector3) getWorldLocation
{
    return [self.WorldTransform applyForward:self.LocalTransform.Translate];
}

- (GLKVector3) getWorldDirectionVector
{
    return [self.WorldTransform applyForward:GLKMatrix3GetColumn(self.LocalTransform.Rotate, 0)];
}

- (GLKVector3) getWorldUpVector
{
    return [self.WorldTransform applyForward:GLKMatrix3GetColumn(self.LocalTransform.Rotate, 1)];
}

- (GLKVector3) getWorldRightVector
{
    return [self.WorldTransform applyForward:GLKMatrix3GetColumn(self.LocalTransform.Rotate, 2)];
}

//...light updates
- (void) updateWorldBound
{
    return;
}

- (void) onFrameChange
{
    // todo
}

@end
