//
//  YSVLCVideoFrame.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/22.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCFrame.h"
#import "YSVLCPLFImage.h"
#import "YSVLCVideoDescriptor.h"

@interface YSVLCVideoFrame : YSVLCFrame

/**
 *
 */
@property (nonatomic, strong, readonly) YSVLCVideoDescriptor *descriptor;

/**
 *
 */
- (int *)linesize;

/**
 *
 */
- (uint8_t **)data;

/**
 *
 */
- (CVPixelBufferRef)pixelBuffer;

/**
 *
 */
- (YSVLCPLFImage *)image;

@end
