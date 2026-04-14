//
//  YSVLCPLFScreen.m
//  YSVLCPlatform
//
//  Created by Single on 2017/2/24.
//  Copyright © 2017年 single. All rights reserved.
//

#import "YSVLCPLFScreen.h"

#if YSVLCPLATFORM_TARGET_OS_MAC

CGFloat YSVLCPLFScreenGetScale(void)
{
    return [NSScreen mainScreen].backingScaleFactor;
}

#elif YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV

CGFloat YSVLCPLFScreenGetScale(void)
{
    return [UIScreen mainScreen].scale;
}

#endif
