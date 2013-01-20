//
//  Chapter6Scene.m
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 4/25/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "TennisTestScene.h"
#import "DSBulletWrappers.h"

@implementation TennisTestScene

- (void) render
{
}

- (void) updateWorld
{
    [m_physicsWorld updateSimulation];
}

- (DSSpatial *) getRootNode
{
    return (DSSpatial*)m_root;
}

- (id) init
{
    if (self = [super init])
    {
        m_root = [[DSNode alloc] init];
        [self buildScene];
        [self buildPhysicsWorld];
        [self bindPhysicsToScene];
    }
    
    return self;
}

- (DSBulletActor*) buildTennisBall
{
    // Set starting world location
    DSTransform *tr = [[DSTransform alloc] initWithIdentityMatrix];
    [tr setTranslateTransform:GLKVector3Make(-0, 10, 0)];
    
    // Set physical properties
    GLfloat radius = 0.03285;
    GLfloat mass = 0.057;
    GLfloat friction = 0.0;
    GLfloat restitution = 1.0;
    GLKVector3 inertia = GLKVector3Make(0, 0, 0);

    // create collision shape
    BtCollisionShape *shape = [[BtCollisionShape alloc] initSphereShapeWithRadius:radius];
    [shape calculateLocalInertiaFromMass:mass andInertia:inertia];
    
    // Create motion state
    BtDefaultMotionState *state = [[BtDefaultMotionState alloc] initWithTrasnsform:tr];
    
    // Create construction info
    BtRigidBodyConstructionInfo *ci = [[BtRigidBodyConstructionInfo alloc] initWithShape:shape andMotionState:state];
    [ci setMass:mass];
    [ci setFriction:friction];
    [ci setRestitution:restitution];
    [ci setLocalInertia:inertia];
    [ci createConstructionInfo];
    
    // Create rigidbody
    BtRigidBody *rigidBody = [[BtRigidBody alloc] initWithConstructionInfo:ci];
    
    // Assign rigidbody to actor
    DSBulletActor *actor = [[[DSBulletActor alloc] init] autorelease];;
    actor.RigidBody = rigidBody;
    actor.MotionState = state;
    actor.CollisionShape = shape;
    actor.ConstructionInfo = ci;
    
    // Release memory
    [rigidBody release];
    [ci release];
    [state release];
    [shape release];
    [tr release];
    
    return actor;
}

- (DSBulletActor*) buildTennisCourt
{
    // Set starting world location
    DSTransform *tr = [[DSTransform alloc] initWithIdentityMatrix];
    [tr setTranslateTransform:GLKVector3Make(0, 0, 0)];
    
    // Set physical properties
    GLfloat mass = 0.0;
    GLfloat restitution = 1.0;
    
    // create collision shape
    BtCollisionShape *shape = [[BtCollisionShape alloc] initStaticPlaneShapeWithNormal:GLKVector3Make(0, 1, 0)
                                                                    andPlaneConstant:0.52];
    
    /*
    BtCollisionShape *shape = [[BtCollisionShape alloc] initStaticPlaneShapeWithNormal:GLKVector3Make(0, 1, 0)
                                                                      andPlaneConstant:3];
    */
    
    // Create motion state
    BtDefaultMotionState *state = [[BtDefaultMotionState alloc] initWithTrasnsform:tr];
    
    // Create construction info
    BtRigidBodyConstructionInfo *ci = [[BtRigidBodyConstructionInfo alloc] initWithShape:shape andMotionState:state];
    [ci setRestitution:restitution];
    [ci setMass:mass];
    [ci createConstructionInfo];
    
    // Create rigidboy
    BtRigidBody *rigidBody = [[BtRigidBody alloc] initWithConstructionInfo:ci];
    
    // Assign rigidbody to actor
    DSBulletActor *actor = [[[DSBulletActor alloc] init] autorelease];
    actor.RigidBody = rigidBody;
    actor.MotionState = state;
    actor.CollisionShape = shape;
    actor.ConstructionInfo = ci;
    
    // Release memory
    [rigidBody release];
    [ci release];
    [state release];
    [shape release];
    [tr release];
    
    return actor;

}

- (void) buildPhysicsWorld
{
    m_physicsWorld = [[DSBulletWorld alloc] init];
    [m_physicsWorld setWorldGravity:GLKVector3Make(0, -9.8, 0)];
    
    DSTransform *ballTransform = [[DSTransform alloc] initWithIdentityMatrix];
    DSTransform *courtTransform = [[DSTransform alloc] initWithIdentityMatrix];
    
    m_tennisBallActor = [self buildTennisBall];
    m_tennisCourtActor = [self buildTennisCourt];
    
    [m_physicsWorld addActor:m_tennisBallActor];
    [m_physicsWorld addActor:m_tennisCourtActor];
    
    [ballTransform release];
    [courtTransform release];
    
    [m_physicsWorld enableDebugDraw];
    
    return;
}


// The Bind method creates the controllers for our geometry, it is the "glue"
// which connects the physics simulation to the 3D geometry entities.
- (void) bindPhysicsToScene
{
    m_tennisBallActorController = [[DSBulletActorController alloc] init];
    
    [m_tennisBallActorController setActor:m_tennisBallActor];
    [m_tennisBallNode setController:m_tennisBallActorController];
    
    return;
}

- (void) buildScene
{
    m_tennisBallNode = [[DSNode alloc] init];
    m_tennisCourtNode = [[DSNode alloc] init];
    [m_tennisCourtNode.LocalTransform setTranslateTransform:GLKVector3Make(0, 0, 0)];
    
    DSGlobalSettings *settings = [DSGlobalSettings getInstance];
    GLKVector2 size = settings.CurrentViewport->ViewportSize;
    GLfloat h = 15.0 * size.y / size.x;
    
    //....init light and light properties
    m_light = [[DSLight alloc] init];
    m_light.On = YES;
    m_light.Type = DS_LT_AMBIENT;
    [m_light setFrameLocation:GLKVector3Make(35, 75, -20) withTarget:GLKVector3Make(0, 0, 0) withRoll:0.0f];
    // [m_light setLocation:GLKVector3Make(0, 30, 0)];
    // [m_light setAxesDirection:GLKVector3Make(0, -1, 0) up:GLKVector3Make(1, 0, 0) right:GLKVector3Make(0, 0, -1)];
    
    [m_light setProjectionMatrix:GLKMatrix4MakeFrustum(-h, h, -h, h, 32, 55)];
    m_light.NearPlane = 6;
    m_light.FarPlane = 100;
    m_light.AmbientColor = GLKVector4Make(0.5, 0.5, 0.5, 1);
    m_light.SpecularColor = GLKVector4Make(0.5, 0.5, 0.5, 1);
    m_light.DiffuseColor = GLKVector4Make(0.5, 0.5, 0.5, 1);
    m_light.SpotCutoff = 10;
    m_light.SpotExponent = 3;
    m_light.Intensity = 0.3;
    
    //...init tennis ball and set tennis ball properties
    m_tennisBallMesh = [[DSTriMesh alloc] initWithObjFile:@"tennisBall" applyTexture:YES];
    m_tennisBallMesh.IsCachingStatic = YES;
    // m_tennisBallMesh.Effect.ShowDebugInfo = YES;
    
    //....create the dice material state
    DSMaterialState *tennisBallMaterial = [[DSMaterialState alloc] init];
    tennisBallMaterial.AmbientColor = GLKVector4Make(0.55, 0.55, 0.55, 1);
    tennisBallMaterial.SpecularColor = GLKVector4Make(0.7, 0.7, 0.7, 1);
    tennisBallMaterial.DiffuseColor = GLKVector4Make(0.5, 0.5, 0.5, 1);
    tennisBallMaterial.EmissiveColor = GLKVector4Make(0, 0, 0, 0);
    tennisBallMaterial.Shininess = 0.1f;
    [m_tennisBallMesh setCurrentGlobalState:tennisBallMaterial];
    [m_tennisBallMesh.LocalTransform setUniformScaleTransform:0.1];
    //[m_tennisBallMesh.LocalTransform setUniformScaleTransform:1.0];
    

    //...init tennis court and set tennis court properties
    m_tennisCourtMesh = [[DSTriMesh alloc] initWithObjFile:@"tennisCourt" applyTexture:YES];
    m_tennisCourtMesh.IsCachingStatic = YES;
    
    //....create the dice material state
    DSMaterialState *tennisCourtMaterial = [[DSMaterialState alloc] init];
    tennisCourtMaterial.AmbientColor = GLKVector4Make(0.3, 0.3, 0.3, 1);
    tennisCourtMaterial.SpecularColor = GLKVector4Make(0.2, 0.2, 0.2, 1);
    tennisCourtMaterial.DiffuseColor = GLKVector4Make(0.3, 0.3, 0.3, 1);
    tennisCourtMaterial.EmissiveColor = GLKVector4Make(0, 0, 0, 0);
    tennisCourtMaterial.Shininess = 0.1f;
    [m_tennisCourtMesh setCurrentGlobalState:tennisCourtMaterial];
    [m_tennisCourtMesh.LocalTransform setUniformScaleTransform:1.0];

    //....create the dice controller, then attach it to the dice geometry
    DSDiceController* ballController = [[DSDiceController alloc] init];
    // [m_tennisCourtNode setController:ballController];
    
    DSLightController* lightController = [[DSLightController alloc] init];
    lightController.Frequency = 0.1;
    // [m_light setController:lightController];
    
    //...update the input manager with new input controllers
    DSInputManager* inputManager = [DSInputManager getInstance];
    [inputManager setController:ballController];
    
    // build scene hierarchy
    [m_root attachChild:m_tennisBallNode];
    [m_root attachChild:m_tennisCourtNode];
    
    // attach lights to scene
    [m_root setLight:m_light];

    // enable shadow map effect on the whole scene
    DSShadowMapEffect *shadowMapEffect = [[DSShadowMapEffect alloc] init];
    [m_root setEffect:shadowMapEffect];
    
    // attach geometries
    [m_tennisBallNode attachChild:m_tennisBallMesh];
    [m_tennisCourtNode attachChild:m_tennisCourtMesh];
    
    [shadowMapEffect release];
    [ballController release];
    [tennisBallMaterial release];
    [tennisCourtMaterial release];
    [lightController release];
    [m_tennisBallMesh release];
    [m_tennisCourtMesh release];
    [m_light release];
}

- (void) dealloc
{
    [m_tennisBallActor release];
    [m_tennisCourtActor release];
    [m_tennisBallActorController release];
    [m_tennisCourtActorController release];
    [m_physicsWorld release];
    [m_root release];
    [super dealloc];
}
@end
