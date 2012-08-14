//
//  DSLight.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/21/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>

@interface DSLight : NSObject
{
@private
    //...light status
    GLenum m_lightID;
    GLboolean m_isEnabled;

    //...light components
    GLKVector4 m_lightAmbient;
    GLKVector4 m_lightDiffuse;
    GLKVector4 m_lightSpecular;

    //...light behavior
    GLKVector4 m_lightPosition;
    GLKVector3 m_lightSpotDirection;
    GLfloat m_lightSpotExponent;
    GLfloat m_lightSpotCutoff;
    GLfloat m_lightConstantAttenuation;
    GLfloat m_lightLinearAttenuation;
    GLfloat m_lightQuadraticAttenuation;
}


- (id)initLightWithID:(GLenum)lightID;

//...light status management
- (void) enable;
- (void) disable;
- (GLboolean) isEnabled;

//...light model management
+ (void) setLightModelAmbientWithColor:(GLKVector4) color;
+ (void) setLightModelTwoSideEnabled:(GLfloat) newValue;

//...light behavior definition
- (void) setPositionAtPoint:(GLKVector3)position withMode:(GLfloat)isPositional;
- (void) setSpotDirection:(GLKVector3)direction;
- (void) setSpotExponentValue:(GLfloat) newValue;
- (void) setSpotCutoffValue:(GLfloat) newValue;
- (void) setAmbientLightWithColor:(GLKVector4) color;
- (void) setDiffuseLightWithColor:(GLKVector4) color;
- (void) setSpecularLightWithColor:(GLKVector4) color;
- (void) setConstantAttenuationValue:(GLfloat) newValue;
- (void) setLinearAttenuationValue:(GLfloat) newValue;
- (void) setQuadraticAttenuationValue:(GLfloat) newValue;

//...void debug
- (void) drawPositionVector;
- (void) drawDirectionVector;

@end

