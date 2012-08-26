//
//  DSTransform.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/1/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GLKit/GLKit.h"
#import "DSObject.h"

@interface DSTransformation : DSObject
{
    GLKMatrix3 m_rotate;
    GLKVector3 m_translate;
    GLKVector3 m_scale;
    
    BOOL m_isIdentity;
    BOOL m_isUniformScale;
}

@property (nonatomic, assign) BOOL IsIdentity;
@property (nonatomic, assign) BOOL IsUniformScale;
@property (nonatomic, assign) GLKMatrix3 Rotate;
@property (nonatomic, assign) GLKVector3 Translate;
@property (nonatomic, assign) GLKVector3 Scale;

// Init Methods
- (id) initWithIdentityMatrix;
- (id) initWithRotation:(GLKMatrix3)rotation withTranslation:(GLKVector3)translation withScale:(GLKVector3)scale isUniform:(BOOL)isUniform;
- (id) initWithTransformation:(DSTransformation*)transformation;

// Setter - Getter Methods
- (void) setRotateTransform:(GLKMatrix3)rotate;
- (GLKMatrix3) getRotateTransform;
- (void) setTranslateTransform:(GLKVector3)translate;
- (GLKVector3) getTranslateTransform;
- (void) setScaleTransform:(GLKVector3)scale;
- (GLKVector3) getScaleTransform;
- (void) setUniformScaleTransform:(float)scale;
- (float) getUniformScaleTransform;
- (GLKMatrix4) getHomogeneousMatrix;

// Helpers
- (float) getMinimumScale;
- (float) getMaximumScale;
- (void) makeIdentity;
- (void) makeUnitScale;
- (void) makeFromHomogeneousMatrix:(GLKMatrix4)matrix;
- (BOOL) isIdentity;
- (BOOL) isUniformScale;

// Algebraic matrix operations
- (GLKVector3) applyForward:(GLKVector3)input;
- (GLKVector3) applyInverse:(GLKVector3)input;
- (void) applyForwardToVector:(GLKVector3*)input destination:(GLKVector3*)output withSize:(int)size; 
- (void) applyInverseToVector:(GLKVector3*)input destination:(GLKVector3*)output withSize:(int)size; 
- (void) product:(DSTransformation*)A by:(DSTransformation*)B;
- (void) inverse:(DSTransformation*)inverse;
- (void) copyFrom:(DSTransformation*)source;

// Algebraic vector operations
- (GLKVector3) invertVector:(GLKVector3)input;

// Validation methods
- (void) dumpTransform;
@end
