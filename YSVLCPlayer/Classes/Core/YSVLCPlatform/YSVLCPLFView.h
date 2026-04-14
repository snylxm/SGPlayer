//
//  YSVLCPLFView.h
//  YSVLCPlatform
//
//  Created by Single on 2017/2/24.
//  Copyright © 2017年 single. All rights reserved.
//

#import "YSVLCPLFObject.h"
#import "YSVLCPLFImage.h"
#import "YSVLCPLFColor.h"

#if YSVLCPLATFORM_TARGET_OS_MAC

typedef NSView YSVLCPLFView;

#elif YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV

typedef UIView YSVLCPLFView;

#endif

void YSVLCPLFViewSetBackgroundColor(YSVLCPLFView *view, YSVLCPLFColor *color);
void YSVLCPLFViewInsertSubview(YSVLCPLFView *superView, YSVLCPLFView *subView, NSInteger index);

YSVLCPLFImage * YSVLCPLFViewGetCurrentSnapshot(YSVLCPLFView *view);
