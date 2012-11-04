//
//  DSTransform.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSTransformation.h"

@implementation DSTransformation

#pragma mark -
#pragma mark Property Setters

@synthesize Rotate = m_rotate;
@synthesize Translate = m_translate;
@synthesize Scale = m_scale;
@synthesize IsIdentity = m_isIdentity;
@synthesize IsUniformScale = m_isUniformScale;

- (void) setRotate:(GLKMatrix3)Rotate
{
    [self setRotateTransform:Rotate];
}

- (void) setTranslate:(GLKVector3)Translate
{
    [self setTranslateTransform:Translate];
}

- (void) setScale:(GLKVector3)Scale
{
    [self setScaleTransform:Scale];
}

- (void) setRotateTransform:(GLKMatrix3)rotate
{
    m_rotate = rotate;
    m_isIdentity = NO;
}

#pragma mark -
#pragma mark Transofrm Class Methods

- (GLKMatrix3) getRotateTransform
{
    return m_rotate;
}

- (void) setTranslateTransform:(GLKVector3)translate
{
    m_translate = translate;
    m_isIdentity = NO;
}

- (GLKVector3) getTranslateTransform
{   
    return m_translate;
}

- (void) setScaleTransform:(GLKVector3)scale
{
    m_scale = scale;

    if ((scale.x == scale.y) &&  (scale.x == scale.z))
        m_isUniformScale = YES;
    else
        m_isUniformScale = NO;
        
    m_isIdentity = NO;
}

- (GLKVector3) getScaleTransform
{
    return m_scale;
}

- (void) setUniformScaleTransform:(float)scale
{
    m_scale.x = scale;
    m_scale.y = scale;
    m_scale.z = scale;
    
    m_isUniformScale = YES;
    m_isIdentity = NO;
}

- (float) getUniformScaleTransform
{
    return m_scale.x;
}

- (GLKMatrix4) getHomogeneousMatrix
{
    GLKMatrix3 scaleMatrix = GLKMatrix3MakeScale(m_scale.x, m_scale.y, m_scale.z);
    GLKMatrix3 RS = GLKMatrix3Multiply(m_rotate, scaleMatrix);
    GLKMatrix4 homogeneousMatrix = GLKMatrix4Make(RS.m00, RS.m01, RS.m02, 0,
                                                  RS.m10, RS.m11, RS.m12, 0,
                                                  RS.m20, RS.m21, RS.m22, 0,
                                                  m_translate.x, m_translate.y, m_translate.z, 1);
    
    return homogeneousMatrix;
}

#pragma mark -
#pragma mark Helpers

- (float) getMinimumScale
{
    return MIN(m_scale.x, MIN(m_scale.y, m_scale.z));
}

- (float) getMaximumScale
{
    return MAX(m_scale.x, MAX(m_scale.y, m_scale.z));
}

- (void) makeIdentity
{
    m_rotate = GLKMatrix3Identity;
    m_translate = GLKVector3Make(0, 0, 0);
    m_scale = GLKVector3Make(1, 1, 1);
    
    m_isIdentity = YES;
}

- (void) makeUnitScale
{
    m_scale.x = 1.0f;
    m_scale.y = 1.0f;
    m_scale.z = 1.0f;
    
    m_isUniformScale = YES;
}

- (BOOL) isIdentity
{
    return m_isIdentity;
}

- (BOOL) isUniformScale
{
    return m_isUniformScale;
}

#pragma mark -
#pragma mark Algebraic operations
- (GLKVector3) applyForward:(GLKVector3)input
{
    if (m_isIdentity) 
        return input;
    
    GLKVector3 output = input;
    output.x *= m_scale.x;
    output.y *= m_scale.y;
    output.z *= m_scale.z;
    output = GLKMatrix3MultiplyVector3(m_rotate, output);
    output = GLKVector3Add(output, m_translate);
    
    return output;
}

- (GLKVector3) applyInverse:(GLKVector3)input
{
    if (m_isIdentity) 
        return input;
    
    if (m_isUniformScale)
    {
        GLKVector3 unscaled = GLKMatrix3MultiplyVector3(GLKMatrix3Transpose(m_rotate),GLKVector3Subtract(input, m_translate));
        return GLKVector3MultiplyScalar(unscaled, 1/[self getUniformScaleTransform]);
    }
    
    GLKVector3 output = GLKMatrix3MultiplyVector3(GLKMatrix3Transpose(m_rotate),GLKVector3Subtract(input, m_translate));
    float fSXY = m_scale.x * m_scale.y;
    float fSXZ = m_scale.x * m_scale.z;
    float fSYZ = m_scale.y * m_scale.z;
    float fInvDet = 1.0f/(fSXY*m_scale.z);
    output.x *= fInvDet * fSYZ;
    output.y *= fInvDet * fSXZ;
    output.z *= fInvDet * fSXY;
    
    return output;
}

- (void) applyForwardToVector:(GLKVector3*)input destination:(GLKVector3*)output withSize:(int)size
{

    if (m_isIdentity) 
    {
        for (int i = 0; i < size; ++i)
        {
            output[i] = input[i];
        }
        
        return;
    }
    
    for (int i = 0; i < size; ++i)
    {
        output[i] = input[i];
        output[i].x *= m_scale.x;
        output[i].y *= m_scale.y;
        output[i].z *= m_scale.z;
        output[i] = GLKMatrix3MultiplyVector3(m_rotate, output[i]);
        output[i] = GLKVector3Add(output[i], m_translate);

        return;
    }

}

- (void) applyInverseToVector:(GLKVector3*)input destination:(GLKVector3*)output withSize:(int)size
{
    if (m_isIdentity) 
    {
        for (int i = 0; i < size; ++i)
        {
            output[i] = input[i];
        }
        
        return;
    }
    
    if (m_isUniformScale)
    {
        for (int i = 0; i < size; ++i)
        {
            GLKVector3 unscaled = GLKMatrix3MultiplyVector3(GLKMatrix3Transpose(m_rotate),GLKVector3Subtract(input[i], m_translate));
            output[i] =  GLKVector3MultiplyScalar(unscaled, 1/[self getUniformScaleTransform]);
        }
        
        return;
    }
    
    for (int i = 0; i < size; ++i)
    {
        output[i] = GLKMatrix3MultiplyVector3(GLKMatrix3Transpose(m_rotate), GLKVector3Subtract(input[i], m_translate));
        float fSXY = m_scale.x * m_scale.y;
        float fSXZ = m_scale.x * m_scale.z;
        float fSYZ = m_scale.y * m_scale.z;
        float fInvDet = 1.0f/(fSXY*m_scale.z);
        
        output[i].x *= fInvDet * fSYZ;
        output[i].y *= fInvDet * fSXZ;
        output[i].z *= fInvDet * fSXY;
    }
    return;
}

// Calculate the product matrix of transformations AxB (different than BxA)
- (void) product:(DSTransformation*)A by:(DSTransformation*)B
{
    if (A.IsIdentity)
    {
        self.Rotate = B.Rotate;
        self.Translate = B.Translate;
        self.Scale = B.Scale;
        self.IsIdentity = B.IsIdentity;
        self.IsUniformScale = B.IsUniformScale;
    }
    
    if (B.IsIdentity)
    {
        self.Rotate = A.Rotate;
        self.Translate = A.Translate;
        self.Scale = A.Scale;
        self.IsIdentity = A.IsIdentity;
        self.IsUniformScale = A.IsUniformScale;
    }
    
    if (A.IsUniformScale && B.IsUniformScale)
    {
        GLKMatrix3 rotate;
        GLKVector3 translate;
        float scaleFactor;
        
        scaleFactor = A.getUniformScaleTransform * B.getUniformScaleTransform;
        rotate = GLKMatrix3Multiply(A.Rotate, B.Rotate);
        translate = GLKVector3Add(GLKVector3MultiplyScalar(GLKMatrix3MultiplyVector3(A.Rotate, B.Translate), A.getUniformScaleTransform), A.Translate);
        
        
        [self setScale:GLKVector3Make(scaleFactor, scaleFactor, scaleFactor)];
        self.Translate = GLKVector3Make(translate.x, translate.y, translate.z);
        self.Rotate = GLKMatrix3Make(rotate.m00, rotate.m01, rotate.m02,
                                     rotate.m10, rotate.m11, rotate.m12,
                                     rotate.m20, rotate.m21, rotate.m22);
        
        self.IsIdentity = NO;
        self.IsUniformScale = YES;
    }
    
    return;
}

// Generates the inverse transformation of the input
- (void) inverse:(DSTransformation*)inverse
{
    //...set the rotation matrix
    self.Rotate = GLKMatrix3Transpose(inverse.Rotate);
    
    //...calculate the inverse of the scale
    float fSXY = inverse.Scale.x * inverse.Scale.y;
    float fSXZ = inverse.Scale.x * inverse.Scale.z;
    float fSYZ = inverse.Scale.y * inverse.Scale.z;
    float fInvDet = 1.0f/(fSXY*inverse.Scale.z);
    self.Scale = GLKVector3Make(fInvDet*fSYZ, fInvDet*fSXZ, fInvDet*fSXY);
    
    //...set translation
    self.Translate = GLKMatrix3MultiplyVector3(GLKMatrix3Multiply(GLKMatrix3MakeScale(self.Scale.x, self.Scale.y, self.Scale.z), self.Rotate), self.Translate);
    self.Translate = GLKVector3MultiplyScalar(self.Translate, -1);
    
    return;
}

// Outputs the inverted vector
- (GLKVector3) invertVector:(GLKVector3)input
{
    //...calculate the inverse of the scale
    float fSXY = self.Scale.x * self.Scale.y;
    float fSXZ = self.Scale.x * self.Scale.z;
    float fSYZ = self.Scale.y * self.Scale.z;
    float fInvDet = 1.0f/(fSXY*self.Scale.z);
    
    GLKVector3 invertedScaleVector = GLKVector3Make(fInvDet*fSYZ, fInvDet*fSXZ, fInvDet*fSXY);
    GLKMatrix3 scaleMatrix = GLKMatrix3MakeScale(invertedScaleVector.x, invertedScaleVector.y, invertedScaleVector.z);
    GLKMatrix3 inversionMatrix = GLKMatrix3Multiply(scaleMatrix, GLKMatrix3Transpose(self.Rotate));
    
    return GLKMatrix3MultiplyVector3(inversionMatrix, input);
}

- (void) makeFromHomogeneousMatrix:(GLKMatrix4)matrix
{
    //..set rotation matrix
    self.Rotate = GLKMatrix3Make(matrix.m00, matrix.m01, matrix.m02,
                                 matrix.m10, matrix.m11, matrix.m12,
                                 matrix.m20, matrix.m21, matrix.m22);
    
    //..set translation vector
    GLKVector4 translate = GLKMatrix4GetColumn(matrix, 3);
    self.Translate = GLKVector3Make(translate.x, translate.y, translate.z);
    
    //..set scale vector
    self.Scale = GLKVector3Make(1, 1, 1);
    
    //..set flags
    self.IsIdentity = NO;
    self.IsUniformScale = YES;
}

#pragma mark -
#pragma mark Initialization methods
- (id) initWithIdentityMatrix
{
    if (self = [super init]) 
    {
        //..set rotation matrix
        self.Rotate = GLKMatrix3Identity;
        
        //..set translation vector
        self.Translate = GLKVector3Make(0, 0, 0);
        
        //..set scale vector
        self.Scale = GLKVector3Make(1.0, 1.0, 1.0);
        
        //..set flags
        self.IsIdentity = YES;
        self.IsUniformScale = YES;
    }
    
    return self;
}

- (id) initWithRotation:(GLKMatrix3)rotation withTranslation:(GLKVector3)translation withScale:(GLKVector3)scale isUniform:(BOOL)isUniform
{
    if (self = [super init])
    {
        //..set rotation matrix
        self.Rotate = rotation;
        
        //..set translation vector
        self.Translate = translation;
        
        //..set scale vector
        self.Scale = scale;
        
        //..set flags
        self.IsIdentity = NO;
        self.IsUniformScale = isUniform;
    }
    
    return self;
}

- (id) initWithTransformation:(DSTransformation*)transformation
{
    if (self = [super init])
    {
        //..set rotation matrix
        self.Rotate = transformation.Rotate;
        
        //..set translation vector
        self.Translate = transformation.Translate;
        
        //..set scale vector
        self.Scale = transformation.Scale;
        
        //..set flags
        self.IsIdentity = transformation.IsIdentity;
        self.IsUniformScale = transformation.IsIdentity;
    }
    
    return self;
}

- (void) copyFrom:(DSTransformation*)source
{
    //..set rotation matrix
    self.Rotate = source.Rotate;
    
    //..set translation vector
    self.Translate = source.Translate;
    
    //..set scale vector
    self.Scale = source.Scale;
    
    //..set flags
    self.IsIdentity = source.IsIdentity;
    self.IsUniformScale = source.IsIdentity;
}


#pragma mark -
#pragma mark Validation
- (void) dumpTransform
{
    NSLog(@"Rotation");
    NSLog(@"-----------------");
    NSLog(@"%f %f %f", self.Rotate.m00, self.Rotate.m10, self.Rotate.m20);
    NSLog(@"%f %f %f", self.Rotate.m01, self.Rotate.m11, self.Rotate.m21);
    NSLog(@"%f %f %f", self.Rotate.m02, self.Rotate.m12, self.Rotate.m22);
    NSLog(@"");
    NSLog(@"Translation");
    NSLog(@"-----------------");
    NSLog(@"%f %f %f", self.Translate.x, self.Translate.y, self.Translate.z);
    NSLog(@"");
    NSLog(@"Scale");
    NSLog(@"-----------------");
    NSLog(@"%f %f %f", self.Scale.x, self.Scale.y, self.Scale.z);
}
@end