//
//  DSBulletSphereActor.h
//  Daisy_Engine
//
//  Created by Luca Paolo Sotgiu on 12/15/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import "DSBulletActor.h"

@interface DSBulletSphereActor : DSBulletActor

- (id) initWithRadius:(GLfloat)radius withTransform:(DSTransform*)transform
             withMass:(GLfloat)mass withInertia:(GLKVector3)inertia;

- (id) initWithRadius:(GLfloat)radius
       withQuaternion:(GLKQuaternion)quaternion withTranslation:(GLKVector3)translation
          withMass:(GLfloat)mass withInertia:(GLKVector3)inertia;

- (id) initWithRadius:(GLfloat)radius
         withRotation:(GLKMatrix3)rotation withTranslation:(GLKVector3)translation
             withMass:(GLfloat)mass withInertia:(GLKVector3)inertia;


@end
