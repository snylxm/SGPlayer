//
//  YSVLCAudioFrame.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/19.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCFrame.h"
#import "YSVLCAudioDescriptor.h"

@interface YSVLCAudioFrame : YSVLCFrame

/**
 *
 */
@property (nonatomic, strong, readonly) YSVLCAudioDescriptor *descriptor;

/**
 *
 */
@property (nonatomic, readonly) int numberOfSamples;

/**
 *
 */
- (int *)linesize;

/**
 *
 */
- (uint8_t **)data;

@end
