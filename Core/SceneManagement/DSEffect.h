//
//  DSEffect.h
//  Chapter6
//
//  Created by Luca Paolo Sotgiu on 5/23/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>

@interface DSEffect : NSObject
{
    GLKVector3* m_colorRGBs;
    GLKVector4* m_colorRGBAs;
    NSMutableArray* m_textures;
    NSMutableArray* m_UVs;
}

@property (nonatomic, assign) GLKVector3 *ColorRGBs;
@property (nonatomic, assign) GLKVector4 *ColorRGBAs;
@property (nonatomic, retain) NSMutableArray *Textures;
@property (nonatomic, retain) NSMutableArray *UVs;

// ...maybe we will have to add a reference to the renderer to call the draw function from the renderer to render this objcet.
- (void) draw;
- (DSEffect*) clone;

@end
