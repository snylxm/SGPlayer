//
//  YSVLCPLFView.m
//  YSVLCPlatform
//
//  Created by Single on 2017/2/24.
//  Copyright © 2017年 single. All rights reserved.
//

#import "YSVLCPLFView.h"
#import "YSVLCPLFScreen.h"

#if YSVLCPLATFORM_TARGET_OS_MAC

void YSVLCPLFViewSetBackgroundColor(YSVLCPLFView *view, YSVLCPLFColor *color)
{
    view.wantsLayer = YES;
    view.layer.backgroundColor = color.CGColor;
}

void YSVLCPLFViewInsertSubview(YSVLCPLFView *superView, YSVLCPLFView *subView, NSInteger index)
{
    if (superView.subviews.count > index) {
        NSView *obj = [superView.subviews objectAtIndex:index];
        [superView addSubview:subView positioned:NSWindowBelow relativeTo:obj];
    } else {
        [superView addSubview:subView];
    }
}

YSVLCPLFImage *YSVLCPLFViewGetCurrentSnapshot(YSVLCPLFView *view)
{
    CGSize size = CGSizeMake(view.bounds.size.width * YSVLCPLFScreenGetScale(),
                             view.bounds.size.height * YSVLCPLFScreenGetScale());
    CGColorSpaceRef rgbColorSpace = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(nil,
                                                 size.width,
                                                 size.height,
                                                 8,
                                                 size.width * 4,
                                                 rgbColorSpace,
                                                 (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    [view.layer renderInContext:context];
    CGImageRef imageRef = CGBitmapContextCreateImage(context);
    NSImage *image = [[NSImage alloc] initWithCGImage:imageRef size:size];
    CGColorSpaceRelease(rgbColorSpace);
    CGContextRelease(context);
    CGImageRelease(imageRef);
    return image;
}

#elif YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV

void YSVLCPLFViewSetBackgroundColor(YSVLCPLFView *view, YSVLCPLFColor *color)
{
    view.backgroundColor = color;
}

void YSVLCPLFViewInsertSubview(YSVLCPLFView *superView, YSVLCPLFView *subView, NSInteger index)
{
    [superView insertSubview:subView atIndex:index];
}

YSVLCPLFImage * YSVLCPLFViewGetCurrentSnapshot(YSVLCPLFView *view)
{
    CGSize size = CGSizeMake(view.bounds.size.width * YSVLCPLFScreenGetScale(),
                             view.bounds.size.height * YSVLCPLFScreenGetScale());
    CGRect rect = CGRectMake(0, 0, size.width, size.height);
    UIGraphicsBeginImageContextWithOptions(size, NO, 0);
    [view drawViewHierarchyInRect:rect afterScreenUpdates:YES];
    YSVLCPLFImage * image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

#endif
