//
//  DSCamera_New.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/27/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSCamera_New.h"
#import "DSRenderer.h"
#import "DSGlobalSettings.h"

@implementation DSCamera_New

@synthesize DMin = m_DMin;
@synthesize DMax = m_DMax;
@synthesize UMin = m_UMin;
@synthesize UMax = m_UMax;
@synthesize RMin = m_RMin;
@synthesize RMax = m_RMax;
@synthesize ViewPortOriginX = m_viewPortOriginX;
@synthesize ViewPortOriginY = m_viewPortOriginY;
@synthesize ViewPortWidth = m_viewPortWidth;
@synthesize ViewPortHeight = m_viewPortHeight;
@synthesize IsViewportChanged = m_isViewportChanged;
@synthesize IsFrustumChanged = m_isFrustumChanged;
@synthesize Renderer = m_renderer;
@synthesize LookAtMatrix = m_lookAtMatrix;
@synthesize CameraMode = m_cameraMode;

#pragma mark -
#pragma mark Camera Frame Managment Methods

- (void) setFrameLocation:(GLKVector3)location 
                direction:(GLKVector3)DVector 
                       up:(GLKVector3)UVector 
                    right:(GLKVector3)RVector
{
    
    self.LocalTransform.Translate = location;
    self.LocalTransform.Rotate = GLKMatrix3MakeWithColumns(GLKVector3Normalize(DVector),
                                                           GLKVector3Normalize(UVector), 
                                                           GLKVector3Normalize(RVector));
    
    [self onFrameChange];
}

- (void) setFrameLocation:(GLKVector3)location 
                 withAxes:(GLKMatrix3)axes
{
    self.LocalTransform.Translate = location;
    self.LocalTransform.Rotate = axes;
    
    [self onFrameChange];
}


- (void) setFrameLocation:(GLKVector3)location
               withTarget:(GLKVector3)target
                 withRoll:(GLfloat)roll
{
    GLKVector3 U,D,R;
    
    U.x = sinf(roll);
    U.y = -cosf(roll);
    U.z = 0;
    
    D.x = target.x - location.x;
    D.y = target.y - location.y;
    D.z = target.z - location.z;
    D = GLKVector3Normalize(D);
    
    R = GLKVector3CrossProduct(U, D);
    R = GLKVector3Normalize(R);
    
    U = GLKVector3CrossProduct(R, D);
    U = GLKVector3Normalize(U);
    
    self.LocalTransform.Translate = location;
    self.LocalTransform.Rotate = GLKMatrix3MakeWithColumns(D, U, R);
    
    [self onFrameChange];
}



- (void) setLocation:(GLKVector3)location
{
    self.LocalTransform.Translate = location;
    
    [self onFrameChange];
}

- (void) setAxesDirection:(GLKVector3)DVector      
                       up:(GLKVector3)UVector 
                    right:(GLKVector3)RVector
{
    self.LocalTransform.Rotate = GLKMatrix3MakeWithColumns(GLKVector3Normalize(DVector),
                                                           GLKVector3Normalize(UVector), 
                                                           GLKVector3Normalize(RVector));
    
    [self onFrameChange];
}

- (void) setAxes:(GLKMatrix3)axes
{
    self.LocalTransform.Rotate = axes;
    
    [self onFrameChange];
}

- (GLKVector3) getLocation
{
    return self.LocalTransform.Translate;
}

- (GLKVector3) getDirectionVector
{
    return GLKVector3Make(self.LocalTransform.Rotate.m00, self.LocalTransform.Rotate.m01, self.LocalTransform.Rotate.m02);
}

- (GLKVector3) getUpVector
{
    return GLKVector3Make(self.LocalTransform.Rotate.m10, self.LocalTransform.Rotate.m11, self.LocalTransform.Rotate.m12);
}

- (GLKVector3) getRightVector
{
    return GLKVector3Make(self.LocalTransform.Rotate.m20, self.LocalTransform.Rotate.m21, self.LocalTransform.Rotate.m22);
}

- (void) updateLookAtMatrix
{
    GLKVector3 eye = [self getLocation];
    GLKVector3 center = GLKVector3Add([self getLocation], [self getDirectionVector]);
    GLKVector3 up = [self getUpVector];
    
    m_lookAtMatrix = GLKMatrix4MakeLookAt(eye.x, eye.y, eye.z,
                                          center.x, center.y, center.z,
                                          up.x, up.y, up.z);
}

//...camera frame (world coordinates)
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

//...camera updates
- (void) updateWorldBound
{
    return;
}

- (void) onFrameChange
{
    
    // computes the world coordinate representations of the frustum culling 
    // planes updated inside the onFrustumChange    
    GLKVector3 DVector = [self getWorldDirectionVector];
    GLKVector3 UVector = [self getWorldUpVector];
    GLKVector3 RVector = [self getWorldRightVector];
    GLKVector3 Location = [self getWorldLocation];    
    GLKVector3 planeNormal;
    GLKVector3 planePoint;
    
    planeNormal = GLKVector3MultiplyScalar(DVector, -1);
    planePoint = GLKVector3Add(Location, GLKVector3MultiplyScalar(DVector, m_DMax));
    DSPlane *farPlane = [[DSPlane alloc] 
                         initPlaneWithNormal:planeNormal
                          andPoint:planePoint];

    planeNormal = GLKVector3MultiplyScalar(DVector, 1);
    planePoint = GLKVector3Add(Location, GLKVector3MultiplyScalar(DVector, m_DMin));
    DSPlane *nearPlane = [[DSPlane alloc] 
                          initPlaneWithNormal:planeNormal
                          andPoint:planePoint];

    planeNormal = GLKVector3Add(GLKVector3MultiplyScalar(RVector, m_normalCoeffLeft[0]), 
                                GLKVector3MultiplyScalar(DVector, m_normalCoeffLeft[1]));
    planePoint = GLKVector3Add(Location, GLKVector3MultiplyScalar(RVector, m_RMin));
    DSPlane *leftPlane = [[DSPlane alloc] 
                             initPlaneWithNormal:planeNormal
                             andPoint:planePoint];

    planeNormal = GLKVector3Add(GLKVector3MultiplyScalar(RVector, m_normalCoeffRight[0]), 
                                GLKVector3MultiplyScalar(DVector, m_normalCoeffRight[1]));
    planePoint = GLKVector3Add(Location, GLKVector3MultiplyScalar(RVector, m_RMax));
    DSPlane *rightPlane = [[DSPlane alloc] 
                          initPlaneWithNormal:planeNormal
                          andPoint:planePoint];

    planeNormal = GLKVector3Add(GLKVector3MultiplyScalar(UVector, m_normalCoeffBottom[0]), 
                                GLKVector3MultiplyScalar(DVector, m_normalCoeffBottom[1]));
    planePoint = GLKVector3Add(Location, GLKVector3MultiplyScalar(UVector, m_UMin));    
    DSPlane *bottomPlane = [[DSPlane alloc] 
                           initPlaneWithNormal:planeNormal
                           andPoint:planePoint];

    planeNormal = GLKVector3Add(GLKVector3MultiplyScalar(UVector, m_normalCoeffTop[0]), 
                                GLKVector3MultiplyScalar(DVector, m_normalCoeffTop[1]));
    planePoint = GLKVector3Add(Location, GLKVector3MultiplyScalar(UVector, m_UMax));    
    DSPlane *topPlane = [[DSPlane alloc] 
                             initPlaneWithNormal:planeNormal
                             andPoint:planePoint];
    
    [m_cullPlane replaceObjectAtIndex:DS_FAR_PLANE withObject:farPlane];
    [m_cullPlane replaceObjectAtIndex:DS_NEAR_PLANE withObject:nearPlane];
    [m_cullPlane replaceObjectAtIndex:DS_LEFT_PLANE withObject:leftPlane];
    [m_cullPlane replaceObjectAtIndex:DS_RIGHT_PLANE withObject:rightPlane];
    [m_cullPlane replaceObjectAtIndex:DS_BOTTOM_PLANE withObject:bottomPlane];
    [m_cullPlane replaceObjectAtIndex:DS_TOP_PLANE withObject:topPlane];
    
    [farPlane release];
    [nearPlane release];
    [leftPlane release];
    [rightPlane release];
    [bottomPlane release];
    [topPlane release];
    
    // This should be a wrapper around a call to updateGS and
    // is executed whenever you set the coordinate  system components
    // DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    [self updateLookAtMatrix];
}

#pragma mark -
#pragma mark Camera View Frustum Managment Methods

- (void) setFrustumDMin:(GLfloat)dmin DMax:(GLfloat)dmax 
                   UMin:(GLfloat)umin UMax:(GLfloat)umax 
                   RMin:(GLfloat)rmin RMax:(GLfloat)rmax
{
    
    // set the view frustum parameters
    m_DMin = dmin;
    m_DMax = dmax;
    m_UMin = umin;
    m_UMax = umax;
    m_RMin = rmin;
    m_RMax = rmax;
    
    [self onFrustumChange];
}

- (void) setFrustumUpFovDegrees:(GLfloat)degrees aspectRatio:(GLfloat)ratio 
DMin:(GLfloat)dmin DMax:(GLfloat)dmax
{
    // extract frustum parameters from the FoV and aspectRatio
    const double DEG2RAD = 3.14159265 / 180;
    
    double tangent = tan(degrees/2 * DEG2RAD);   // tangent of half fovY
    double height = dmax * tangent;          // half height of near plane
    double width = height * ratio;      // half width of near plane
    
    // params: left, right, bottom, top, near, far
    m_DMin = dmin;
    m_DMax = dmax;
    m_UMin = - height;
    m_UMax = height;
    m_RMin = - width;
    m_RMax = width;
    
    [self onFrustumChange];
}

- (void) getFrustumDMin:(GLfloat*)dmin DMax:(GLfloat*)dmax 
                   UMin:(GLfloat*)umin UMax:(GLfloat*)umax 
                   RMin:(GLfloat*)rmin RMax:(GLfloat*)rmax
{
    *dmin = self.DMin;
    *dmax = self.DMax;
    *umin = self.UMin;
    *umax = self.UMax;
    *rmin = self.RMin;
    *rmax = self.RMax;
}

- (void) onFrustumChange
{
    // Update culling coefficients...calculate denominator
    GLfloat Normal_Left_Denominator = sqrtf(m_DMin*m_DMin + m_RMin*m_RMin);
    GLfloat Normal_Right_Denominator = sqrtf(m_DMin*m_DMin + m_RMax*m_RMax);
    GLfloat Normal_Bottom_Denominator = sqrtf(m_DMin*m_DMin + m_UMin*m_UMin);
    GLfloat Normal_Top_Denominator = sqrtf(m_DMin*m_DMin + m_UMax*m_UMax);    
    
    // Left plane coefficients
    m_normalCoeffLeft[0] = + m_DMin / Normal_Left_Denominator;
    m_normalCoeffLeft[1] = - m_RMin / Normal_Left_Denominator;

    // Right plane coefficients
    m_normalCoeffRight[0] = - m_DMin / Normal_Right_Denominator;
    m_normalCoeffRight[1] = + m_RMax / Normal_Right_Denominator;
    
    // Left plane coefficients
    m_normalCoeffBottom[0] = + m_DMin / Normal_Bottom_Denominator;
    m_normalCoeffBottom[1] = - m_UMin / Normal_Bottom_Denominator;
    
    // Left plane coefficients
    m_normalCoeffTop[0] = - m_DMin / Normal_Top_Denominator;
    m_normalCoeffTop[1] = + m_UMax / Normal_Top_Denominator;
    
    // update the renderer state (add matrix in the GL_MODELVIEW matrix stack)
    // the renderer has the camera attached and performs an update to his state
    if (self.Renderer != nil)
        [self.Renderer updateFrustumTransform];
}

#pragma mark -
#pragma mark Camera View Port Managment Methods

- (void) setViewPortOriginX:(GLfloat)x OriginY:(GLfloat)y Width:(GLfloat)w Height:(GLfloat)h
{
    m_viewPortOriginX = x;
    m_viewPortOriginY = y;
    m_viewPortWidth = w;
    m_viewPortHeight = h;
    
    [self onViewPortChange];
}

- (void) getViewPortOriginX:(GLfloat*)x OriginY:(GLfloat*)y Width:(GLfloat*)w Height:(GLfloat*)h
{
    *x = self.ViewPortOriginX;
    *y = self.ViewPortOriginY;
    *w = self.ViewPortWidth;
    *h = self.ViewPortHeight;
}

- (void) onViewPortChange
{
    // update the renderer state (add matrix in the GL_MODELVIEW matrix stack)
    // the renderer has the camera attached and performs an update to his state
    // reflecting the viewport changes
    [self.Renderer updateViewportTransform];
    
    m_isViewportChanged = YES;
}


#pragma mark -
#pragma mark Culling Management Methods

// Retrieve the status
- (int) getPlaneState
{
    return m_cullingState;
}

- (void) setPlaneState:(int)state
{ 
    m_cullingState = state;
    return;
}


// This function compares the worldbound to the viewfrustum
// planes (in world coordinates)
- (BOOL) isBoundCulled:(DSBoundingVolume*)boundVolume
{
    
    //...check for each plane if the culling check is passed or not
    for (int i = 0; i < m_cullPlanesQuantity; ++i)
    {
        DSPlane* plane = [m_cullPlane objectAtIndex:i];
        GLint side = [boundVolume wichSideOfPlane:plane];
        
        if (side < 0)
        {
            // object is on negative side. Cull it.
            return YES;
        }
        
        if (side > 0)
        {
            // object is on positive side of the plane.
            // There is no need to compare subobjects against this plane
            // so make it inactive
            m_cullingState &= ~m_cullMask[i];
        }

    }

    return NO;
}

#pragma mark -
#pragma mark Initialization Methods
- (id) init
{
    if (self = [super init])
    {
        
        // Camera view frustum defaults are calculated starting from
        // the screen widht/height to keep a consistent aspect ratio
        DSGlobalSettings *settings = [DSGlobalSettings getInstance];
        GLfloat h = 4.0f * settings.ScreenHeight / settings.ScreenWidth;
        
        // Default Frustum Definition
        [self setFrustumDMin:5 DMax:10 UMin:-h/2 UMax:h/2 RMin:-2 RMax:2];
        
        // Default Viewport Definition
        [self setViewPortOriginX:0 OriginY:0 Width:settings.ScreenWidth Height:settings.ScreenHeight];
        
        // set the number of planes
        m_cullPlanesQuantity = DS_CULL_PLANES;
        
        // initialize the frustum plane state to be all checked
        m_cullingState = DS_CULL_FAR_PLANE | DS_CULL_NEAR_PLANE |
                            DS_CULL_BOTTOM_PLANE | DS_CULL_TOP_PLANE |
                            DS_CULL_LEFT_PLANE | DS_CULL_RIGHT_PLANE;
        
        // initialize culling planes and masks array
        // culling planes are updated during the onFrameChange method
        m_cullPlane = [[NSMutableArray alloc] initWithCapacity:m_cullPlanesQuantity];
        [m_cullPlane addObject:[[[DSPlane alloc] init] autorelease]];
        [m_cullPlane addObject:[[[DSPlane alloc] init] autorelease]];
        [m_cullPlane addObject:[[[DSPlane alloc] init] autorelease]];
        [m_cullPlane addObject:[[[DSPlane alloc] init] autorelease]];
        [m_cullPlane addObject:[[[DSPlane alloc] init] autorelease]];
        [m_cullPlane addObject:[[[DSPlane alloc] init] autorelease]];
        
        // fill cull masks array
        m_cullMask[DS_FAR_PLANE] = DS_CULL_FAR_PLANE;
        m_cullMask[DS_NEAR_PLANE] = DS_CULL_NEAR_PLANE;
        m_cullMask[DS_TOP_PLANE] = DS_CULL_TOP_PLANE;
        m_cullMask[DS_BOTTOM_PLANE] = DS_CULL_BOTTOM_PLANE;
        m_cullMask[DS_LEFT_PLANE] = DS_CULL_LEFT_PLANE;
        m_cullMask[DS_RIGHT_PLANE] = DS_CULL_RIGHT_PLANE;

        m_cameraMode = DS_CAMERA_MODE_PERSPECTIVE;
        m_isViewportChanged = YES;
        m_isFrustumChanged = YES;
        
        // camera location is defaulted to the OpenGL standard position
        GLKVector3 location = GLKVector3Make(0, 0, 0);
        GLKVector3 direction = GLKVector3Make(0, 0, -1);
        GLKVector3 up = GLKVector3Make(0, 1, 0);
        GLKVector3 right = GLKVector3Make(1, 0, 0);
        [self setFrameLocation:location direction:direction up:up right:right];
    }
    
    return self;
}

- (void) dealloc
{
    [m_cullPlane release];
    [super dealloc];
}


@end
