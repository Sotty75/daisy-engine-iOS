//
//  DSVisual.h
//  SimpleWireframe
//
//  Created by Luca Paolo Sotgiu on 2/26/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "GLKit/GLKit.h"
#import "DSObject.h"

@interface DSViewPort : DSObject
{
@public
    GLKVector3 ClearColor;
    GLKVector2 LowerLeft;
    GLKVector2 ViewportSize;
}
@end

