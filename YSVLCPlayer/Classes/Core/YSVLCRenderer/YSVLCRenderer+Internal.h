//
//  YSVLCRenderer+Internal.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/11/1.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCRenderable.h"
#import "YSVLCAudioDescriptor.h"
#import "YSVLCAudioRenderer.h"
#import "YSVLCVideoRenderer.h"
#import "YSVLCClock+Internal.h"

@class YSVLCAudioFormatter;

@interface YSVLCAudioRenderer () <YSVLCRenderable>

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithClock:(YSVLCClock *)clock;

/**
 *
 */
@property (nonatomic) Float64 rate;

/**
 *
 */
@property (nonatomic, copy, readonly) YSVLCAudioDescriptor *descriptor;

@end

@interface YSVLCVideoRenderer () <YSVLCRenderable>

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithClock:(YSVLCClock *)clock;

/**
 *
 */
@property (nonatomic) Float64 rate;

@end
