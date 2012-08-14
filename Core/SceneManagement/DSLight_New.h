//
//  DSLight_New.h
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


@interface DSLight_New : DSSpatial
{
    //...light status
    DS_LIGHT_TYPE m_lightType;
    GLboolean m_on;
    GLboolean m_attenuate;
    
    //...light components
    GLKVector4 m_lightAmbient;
    GLKVector4 m_lightDiffuse;
    GLKVector4 m_lightSpecular;
    
    //...light behavior
    GLfloat m_lightIntensity;
    GLfloat m_lightConstantAttenuation;
    GLfloat m_lightLinearAttenuation;
    GLfloat m_lightQuadraticAttenuation;

    //...spot light parameters
    GLfloat m_lightSpotExponent;
    GLfloat m_lightSpotCutoff;
}

@property (nonatomic, assign) DS_LIGHT_TYPE LightType;
@property (nonatomic, assign) GLboolean On;
@property (nonatomic, assign) GLboolean Attenuate;
@property (nonatomic, assign) GLKVector4 LightAmbient;
@property (nonatomic, assign) GLKVector4 LightDiffuse;
@property (nonatomic, assign) GLKVector4 LightSpecular;
@property (nonatomic, assign) GLfloat LightIntensity;
@property (nonatomic, assign) GLfloat LightConstantAttenuation;
@property (nonatomic, assign) GLfloat LightLinearAttenuation;
@property (nonatomic, assign) GLfloat LightQuadraticAttenuation;
@property (nonatomic, assign) GLfloat LightSpotExponent;
@property (nonatomic, assign) GLfloat LightSpotCutoff;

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
