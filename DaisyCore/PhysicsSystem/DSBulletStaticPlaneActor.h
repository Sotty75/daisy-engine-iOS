//
//  DSBulletPlaneActor.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBulletActor.h"
#import "DSTransform.h"

@interface DSBulletStaticPlaneActor : DSBulletActor


- (id) initWithNormal:(GLKVector3)normal withConstant:(GLfloat)constant
        withTransform:(DSTransform*)transform withInertia:(GLKVector3)inertia;

- (id) initWithNormal:(GLKVector3)normal withConstant:(GLfloat)constant
       withQuaternion:(GLKQuaternion)quaternion withTranslation:(GLKVector3)translation
          withInertia:(GLKVector3)inertia;

- (id) initWithNormal:(GLKVector3)normal withConstant:(GLfloat)constant
       withRotation:(GLKMatrix3)rotation withTranslation:(GLKVector3)translation
          withInertia:(GLKVector3)inertia;

@end
