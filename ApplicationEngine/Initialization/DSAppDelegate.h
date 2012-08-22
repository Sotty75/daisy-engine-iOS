//
//  DSAppDelegate.h
//  OpenGLTest
//
//  Created by Luca Paolo Sotgiu on 1/8/12.
//  Copyright (c) 2012 Sotty Systems. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "DSOpenGLView.h"

@interface DSAppDelegate : UIResponder <UIApplicationDelegate>
{
    UIWindow *renderingWindow;
    DSOpenGLView *m_openGLView;
}


@end
