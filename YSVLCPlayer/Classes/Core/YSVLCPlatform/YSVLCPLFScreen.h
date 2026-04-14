//
//  YSVLCPLFScreen.h
//  YSVLCPlatform
//
//  Created by Single on 2017/2/24.
//  Copyright © 2017年 single. All rights reserved.
//

#import "YSVLCPLFObject.h"

#if YSVLCPLATFORM_TARGET_OS_MAC

typedef NSScreen YSVLCPLFScreen;

#elif YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV

typedef UIScreen YSVLCPLFScreen;

#endif

CGFloat YSVLCPLFScreenGetScale(void);
