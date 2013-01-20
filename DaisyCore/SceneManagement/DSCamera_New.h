//
//  DSCamera_New.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSNode.h"

#define DS_CULL_FAR_PLANE 1
#define DS_CULL_NEAR_PLANE 2
#define DS_CULL_BOTTOM_PLANE 4
#define DS_CULL_TOP_PLANE 8
#define DS_CULL_LEFT_PLANE 16
#define DS_CULL_RIGHT_PLANE 32
#define DS_CULL_PLANES 6

typedef enum tag_DS_CAMERA_MODE
{
    DS_CAMERA_MODE_ORTHOGRAPHIC,
    DS_CAMERA_MODE_PERSPECTIVE,
    DS_CAMERA_MODE_QUANTITY
}
DS_CAMERA_MODE;

@class DSRenderer;

typedef enum tag_DSFrustumPlanes
{   
    DS_FAR_PLANE,
    DS_NEAR_PLANE,
    DS_BOTTOM_PLANE,
    DS_TOP_PLANE,
    DS_LEFT_PLANE,
    DS_RIGHT_PLANE
}
DSFrustumPlanes;

@interface DSCamera_New : DSSpatial
{
    // Camera Definition Data
    // The Local Translation vector is used to store the eye position of the camera
    // The Local Rotation matrix columns will store the D U R vectors defining the camera orientation
    
    // Camera view frustum
    GLfloat m_DMin;
    GLfloat m_DMax;
    GLfloat m_UMin;
    GLfloat m_UMax;
    GLfloat m_RMin;
    GLfloat m_RMax;
    
    // View Frustum Planes Normal Coefficients
    GLfloat m_normalCoeffLeft[2];   // left plane coefficients
    GLfloat m_normalCoeffRight[2];   // right plane coefficients
    GLfloat m_normalCoeffTop[2];   // top plane coefficients
    GLfloat m_normalCoeffBottom[2];   // bottom plane coefficients
    
    // Viewport Definition
    GLfloat m_viewPortOriginX;
    GLfloat m_viewPortOriginY;
    GLfloat m_viewPortWidth;
    GLfloat m_viewPortHeight;
    
    // Planes culling
    unsigned int m_cullingState;
    unsigned int m_cullPlanesQuantity;
    NSMutableArray *m_cullPlane;
    GLint m_cullMask[DS_CULL_PLANES];
    
    // Viewport and Frustum Status, consumed by the renderer
    DS_CAMERA_MODE m_cameraMode;
    GLboolean m_isViewportChanged;
    GLboolean m_isFrustumChanged;
    
    // LookAt Matrix
    GLKMatrix4 m_lookAtMatrix;
    
    // DSRenderer instance owning the camera
    DSRenderer *m_renderer;
}

@property (nonatomic, readonly) GLfloat DMin;
@property (nonatomic, readonly) GLfloat DMax;
@property (nonatomic, readonly) GLfloat UMin;
@property (nonatomic, readonly) GLfloat UMax;
@property (nonatomic, readonly) GLfloat RMin;
@property (nonatomic, readonly) GLfloat RMax;
@property (nonatomic, readonly) GLfloat ViewPortOriginX;
@property (nonatomic, readonly) GLfloat ViewPortOriginY;
@property (nonatomic, readonly) GLfloat ViewPortWidth;
@property (nonatomic, readonly) GLfloat ViewPortHeight;
@property (nonatomic, readwrite) DS_CAMERA_MODE CameraMode;
@property (nonatomic, readwrite) GLboolean IsViewportChanged;
@property (nonatomic, readwrite) GLboolean IsFrustumChanged;
@property (nonatomic, readwrite) GLKMatrix4 LookAtMatrix;
@property (nonatomic, retain) DSRenderer *Renderer;

//...Camera Frame Management Methods
- (void) setFrameLocation:(GLKVector3)location 
                direction:(GLKVector3)DVector 
                       up:(GLKVector3)UVector 
                    right:(GLKVector3)RVector;

- (void) setFrameLocation:(GLKVector3)location 
                 withAxes:(GLKMatrix3)axes;

- (void) setFrameLocation:(GLKVector3)location
               withTarget:(GLKVector3)target
                 withRoll:(GLfloat)roll;

- (void) setLocation:(GLKVector3)location;

- (void) setAxesDirection:(GLKVector3)DVector      
                       up:(GLKVector3)UVector 
                    right:(GLKVector3)RVector;

- (void) setAxes:(GLKMatrix3)axes;

- (void) updateLookAtMatrix;

- (GLKVector3) getLocation;
- (GLKVector3) getDirectionVector;
- (GLKVector3) getUpVector;
- (GLKVector3) getRightVector;

- (GLKVector3) getWorldLocation;
- (GLKVector3) getWorldDirectionVector;
- (GLKVector3) getWorldUpVector;
- (GLKVector3) getWorldRightVector;

- (void) updateWorldBound;
- (void) onFrameChange;

//...Camera Frustum Management
- (void) setFrustumDMin:(GLfloat)dmin DMax:(GLfloat)dmax 
                   UMin:(GLfloat)umin UMax:(GLfloat)umax 
                   RMin:(GLfloat)rmin RMax:(GLfloat)rmax;

- (void) setFrustumUpFovDegrees:(GLfloat)degrees aspectRatio:(GLfloat)ratio 
                           DMin:(GLfloat)dmin DMax:(GLfloat)dmax;

- (void) getFrustumDMin:(GLfloat*)dmin DMax:(GLfloat*)dmax 
                   UMin:(GLfloat*)umin UMax:(GLfloat*)umax 
                   RMin:(GLfloat*)rmin RMax:(GLfloat*)rmax;

- (void) onFrustumChange;

//...Camera Viewport Management Methods
- (void) setViewPortOriginX:(GLfloat)x OriginY:(GLfloat)y Width:(GLfloat)w Height:(GLfloat)h;
- (void) getViewPortOriginX:(GLfloat*)x OriginY:(GLfloat*)y Width:(GLfloat*)w Height:(GLfloat*)h;
- (void) onViewPortChange;

//...Camera Culling Methods
- (int) getPlaneState;
- (void) setPlaneState:(int)state;
- (BOOL) isBoundCulled:(DSBoundingVolume*)boundVolume;

@end
