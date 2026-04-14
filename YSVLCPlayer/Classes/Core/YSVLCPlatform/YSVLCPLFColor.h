//
//  YSVLCPLFColor.h
//  YSVLCPlatform
//
//  Created by Single on 2017/2/24.
//  Copyright © 2017年 single. All rights reserved.
//

#import "YSVLCPLFObject.h"

#if YSVLCPLATFORM_TARGET_OS_MAC

typedef NSColor YSVLCPLFColor;

#elif YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV

typedef UIColor YSVLCPLFColor;

#endif
