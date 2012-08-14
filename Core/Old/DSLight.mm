//
//  DSLight.m
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/21/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSLight.h"

@implementation DSLight

//...lightModel properties
static GLKVector4 m_lightModelAmbient = {0.2, 0.2, 0.2, 1.0};
static GLfloat m_lightModelTwoSide = GL_FALSE;

- (id)initLightWithID:(GLenum)lightID
{
    if (self = [super init])
    {
        //...init properties with default values
        m_lightID = lightID;
        m_isEnabled = GL_FALSE;
        
        //..apply light model properties
        // glLightModelfv(GL_LIGHT_MODEL_AMBIENT, m_lightModelAmbient.v);
        // glLightModelf(GL_LIGHT_MODEL_TWO_SIDE, m_lightModelTwoSide);
        
        //...light behavior
        m_lightPosition.x = 0.0;
        m_lightPosition.y = 0.0;
        m_lightPosition.z = 1.0;
        m_lightPosition.w = 0.0;
        m_lightAmbient.r = 0.0;
        m_lightAmbient.g = 0.0;
        m_lightAmbient.b = 0.0;
        m_lightAmbient.a = 1.0;    
        
        if (lightID == GL_LIGHT0)
        {
            m_lightDiffuse.r = 1.0;
            m_lightDiffuse.g = 1.0;
            m_lightDiffuse.b = 1.0;
            m_lightDiffuse.a = 1.0;
            m_lightSpecular.r = 1.0;
            m_lightSpecular.g = 1.0;
            m_lightSpecular.b = 1.0;
            m_lightSpecular.a = 1.0;
        }
        else
        {
            m_lightDiffuse.r = 0.0;
            m_lightDiffuse.g = 0.0;
            m_lightDiffuse.b = 0.0;
            m_lightDiffuse.a = 1.0;
            m_lightSpecular.r = 0.0;
            m_lightSpecular.g = 0.0;
            m_lightSpecular.b = 0.0;
            m_lightSpecular.a = 1.0;
        }
        m_lightSpotDirection.x = 0.0;
        m_lightSpotDirection.y = 0.0;
        m_lightSpotDirection.z = -1.0;
        m_lightSpotExponent = 0.0f;;
        m_lightSpotCutoff = 180.0;
        m_lightConstantAttenuation = 1.0;
        m_lightLinearAttenuation = 0.0;
        m_lightQuadraticAttenuation = 0.0;
        
        //...apply light behavior
        glLightfv(m_lightID, GL_POSITION, m_lightPosition.v);
        glLightfv(m_lightID, GL_AMBIENT, m_lightAmbient.v);
        glLightfv(m_lightID, GL_DIFFUSE, m_lightDiffuse.v);
        glLightfv(m_lightID, GL_SPECULAR, m_lightSpecular.v);
        glLightfv(m_lightID, GL_SPOT_DIRECTION, m_lightSpotDirection.v);
        glLightf(m_lightID, GL_SPOT_EXPONENT, m_lightSpotExponent);
        glLightf(m_lightID, GL_SPOT_CUTOFF, m_lightSpotCutoff);
        glLightf(m_lightID, GL_CONSTANT_ATTENUATION, m_lightConstantAttenuation);
        glLightf(m_lightID, GL_LINEAR_ATTENUATION, m_lightLinearAttenuation);
        glLightf(m_lightID, GL_QUADRATIC_ATTENUATION, m_lightQuadraticAttenuation);

    }
    
    return self;
}

//...light status management
- (void) enable
{
    m_isEnabled = GL_TRUE;
    glEnable(m_lightID);
}

- (void) disable
{
    m_isEnabled = GL_FALSE;
    glDisable(m_lightID);
}

- (GLboolean) isEnabled
{
    return m_isEnabled;
}

//...light model management
+ (void) setLightModelAmbientWithColor:(GLKVector4) color
{
    m_lightModelAmbient.r = color.r;
    m_lightModelAmbient.g = color.g;
    m_lightModelAmbient.b = color.b;
    m_lightModelAmbient.a = color.a;
    
    glLightModelfv(GL_LIGHT_MODEL_AMBIENT, m_lightModelAmbient.v);
    
    return;
}

+ (void) setLightModelTwoSideEnabled:(GLfloat) newValue
{
    m_lightModelTwoSide = newValue;
    glLightModelf(GL_LIGHT_MODEL_TWO_SIDE, m_lightModelTwoSide);
    
    return;
}

//...light behavior definition
- (void) setPositionAtPoint:(GLKVector3)position withMode:(GLfloat)isPositional
{
    m_lightPosition.x = position.x;
    m_lightPosition.y = position.y;
    m_lightPosition.z = position.z;
    m_lightPosition.w = isPositional;
    glLightfv(m_lightID, GL_POSITION, m_lightPosition.v);
    
    return;
}

- (void) setSpotDirection:(GLKVector3)direction
{
    // for us the spot direction is a versor in the direction
    // of the spot starting from the actual spot position
    m_lightSpotDirection.x = direction.x;
    m_lightSpotDirection.y = direction.y;
    m_lightSpotDirection.z = direction.z;
    glLightfv(m_lightID, GL_SPOT_DIRECTION, m_lightSpotDirection.v);
    
    return;

}

- (void) setSpotExponentValue:(GLfloat) newValue
{
    m_lightSpotExponent = newValue;
    glLightf(m_lightID, GL_SPOT_EXPONENT, m_lightSpotExponent);
    
    return;
}

- (void) setSpotCutoffValue:(GLfloat) newValue
{
    m_lightSpotCutoff = newValue;
    glLightf(m_lightID, GL_SPOT_CUTOFF, m_lightSpotCutoff);
    
    return;
}

- (void) setAmbientLightWithColor:(GLKVector4) color
{
    m_lightAmbient.r = color.r;
    m_lightAmbient.g = color.g;
    m_lightAmbient.b = color.b;
    m_lightAmbient.a = color.a;
    glLightfv(m_lightID, GL_AMBIENT, m_lightAmbient.v);
    
    return;
}

- (void) setDiffuseLightWithColor:(GLKVector4) color
{
    m_lightDiffuse.r = color.r;
    m_lightDiffuse.g = color.g;
    m_lightDiffuse.b = color.b;
    m_lightDiffuse.a = color.a;
    glLightfv(m_lightID, GL_DIFFUSE, m_lightDiffuse.v);
    
    return;
}

- (void) setSpecularLightWithColor:(GLKVector4) color
{
    m_lightSpecular.r = color.r;
    m_lightSpecular.g = color.g;
    m_lightSpecular.b = color.b;
    m_lightSpecular.a = color.a;
    glLightfv(m_lightID, GL_SPECULAR, m_lightSpecular.v);
    
    return;
}

- (void) setConstantAttenuationValue:(GLfloat) newValue
{
    m_lightConstantAttenuation = newValue;
    glLightf(m_lightID, GL_CONSTANT_ATTENUATION, m_lightConstantAttenuation);
    
    return;
}

- (void) setLinearAttenuationValue:(GLfloat) newValue
{
    m_lightLinearAttenuation = newValue;
    glLightf(m_lightID, GL_LINEAR_ATTENUATION, m_lightLinearAttenuation);
    
    return;
}

- (void) setQuadraticAttenuationValue:(GLfloat) newValue
{
    m_lightQuadraticAttenuation = newValue;
    glLightf(m_lightID, GL_QUADRATIC_ATTENUATION, m_lightQuadraticAttenuation);
    
    return;
}

//...void debug
- (void) drawPositionVector
{
    glColor4f(0.5, 0.5, 0, 1);
    glDisable(GL_LIGHTING);
    GLfloat positionVector[6] = {0, 0, 0, m_lightPosition.x, m_lightPosition.y, m_lightPosition.z};
    glVertexPointer(3, GL_FLOAT, 0, positionVector);
    glEnableClientState(GL_VERTEX_ARRAY);
    glDrawArrays(GL_LINES, 0, 2);
    glDisableClientState(GL_VERTEX_ARRAY);
    glEnable(GL_LIGHTING);
}

- (void) drawDirectionVector
{
    glColor4f(1, 0, 0, 1);
    glDisable(GL_LIGHTING);
    GLfloat directionVector[6] = {
        m_lightPosition.x, 
        m_lightPosition.y, 
        m_lightPosition.z, 
        m_lightPosition.x + m_lightSpotDirection.x, 
        m_lightPosition.y + m_lightSpotDirection.y, 
        m_lightPosition.z + m_lightSpotDirection.z
    };
    glVertexPointer(3, GL_FLOAT, 0, directionVector);
    glEnableClientState(GL_VERTEX_ARRAY);
    glDrawArrays(GL_LINES, 0, 2);
    glDisableClientState(GL_VERTEX_ARRAY);
    glEnable(GL_LIGHTING);

}
@end
