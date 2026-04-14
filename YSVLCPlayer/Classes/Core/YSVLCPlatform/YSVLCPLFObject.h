//
//  YSVLCPLFObject.h
//  YSVLCPlatform
//
//  Created by Single on 2017/2/24.
//  Copyright © 2017年 single. All rights reserved.
//

#ifndef YSVLCPLFObject_h
#define YSVLCPLFObject_h

#import "YSVLCPLFTargets.h"

#if YSVLCPLATFORM_TARGET_OS_MAC

#import <Cocoa/Cocoa.h>

#elif YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV

#import <UIKit/UIKit.h>

#endif

#endif /* YSVLCPLFObject_h */
