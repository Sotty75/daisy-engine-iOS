//
//  DSLight.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSSpatial.h"

typedef enum tag_DS_LIGHT_TYPE
{
    DS_LT_AMBIENT,
    DS_LT_DIRECTIONAL,
    DS_LT_POINT,
    DS_LT_SPOT,
    DS_LT_QUANTITY
}
DS_LIGHT_TYPE;


@interface DSLight : DSSpatial
{
    //...light status
    DS_LIGHT_TYPE m_lightType;
    GLboolean m_on;
    GLboolean m_attenuate;
    
    //...light components
    GLKVector4 m_lightAmbientColor;
    GLKVector4 m_lightDiffuseColor;
    GLKVector4 m_lightSpecularColor;
    
    //...light behavior
    GLfloat m_lightIntensity;
    GLfloat m_lightConstantAttenuation;
    GLfloat m_lightLinearAttenuation;
    GLfloat m_lightQuadraticAttenuation;

    //...spot light parameters
    GLfloat m_lightSpotExponent;
    GLfloat m_lightSpotCutoff;
    
    // LookAt Matrix (used for shadow mapping)
    GLKMatrix4 m_lookAtMatrix;
    GLKMatrix4 m_projectionMatrix;
    GLfloat m_nearPlane;
    GLfloat m_farPlane;
}

@property (nonatomic, readwrite) DS_LIGHT_TYPE Type;
@property (nonatomic, readwrite) GLboolean On;
@property (nonatomic, readwrite) GLboolean Attenuate;
@property (nonatomic, readwrite) GLKVector4 AmbientColor;
@property (nonatomic, readwrite) GLKVector4 DiffuseColor;
@property (nonatomic, readwrite) GLKVector4 SpecularColor;
@property (nonatomic, readwrite) GLfloat Intensity;
@property (nonatomic, readwrite) GLfloat ConstantAttenuation;
@property (nonatomic, readwrite) GLfloat LinearAttenuation;
@property (nonatomic, readwrite) GLfloat QuadraticAttenuation;
@property (nonatomic, readwrite) GLfloat SpotExponent;
@property (nonatomic, readwrite) GLfloat SpotCutoff;
@property (nonatomic, readwrite) GLKMatrix4 LookAtMatrix;
@property (nonatomic, readwrite) GLKMatrix4 ProjectionMatrix;
@property (nonatomic, readwrite) GLfloat NearPlane;
@property (nonatomic, readwrite) GLfloat FarPlane;


// initialization method
- (id) initWithType:(DS_LIGHT_TYPE)type;

//...light Spatial Methods
- (void) setFrameLocation:(GLKVector3)location 
                direction:(GLKVector3)DVector 
                       up:(GLKVector3)UVector 
                    right:(GLKVector3)RVector;
- (void) setFrameLocation:(GLKVector3)location 
                 withAxes:(GLKMatrix3)axes;
- (void) setLocation:(GLKVector3)location;
- (void) setAxesDirection:(GLKVector3)DVector      
                       up:(GLKVector3)UVector 
                    right:(GLKVector3)RVector;
- (void) setAxes:(GLKMatrix3)axes;
- (void) setFrameLocation:(GLKVector3)location
               withTarget:(GLKVector3)target
                 withRoll:(GLfloat)roll;
- (GLKVector3) getLocation;
- (GLKVector3) getDirectionVector;
- (GLKVector3) getUpVector;
- (GLKVector3) getRightVector;

//...methods for directional lights
- (void) setDirection:(GLKVector3)direction;

//...light frame (world cooirdinates)
- (GLKVector3) getWorldLocation;
- (GLKVector3) getWorldDirectionVector;
- (GLKVector3) getWorldUpVector;
- (GLKVector3) getWorldRightVector;

//...light updates
- (void) updateWorldBound;
- (void) onFrameChange;

@end
