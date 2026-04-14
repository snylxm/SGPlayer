//
//  YSVLCCodecDescriptor.h
//  YSVLCPlayer
//
//  Created by Single on 2018/11/15.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCTimeLayout.h"
#import "YSVLCFFmpeg.h"
#import "YSVLCTrack.h"

@interface YSVLCCodecDescriptor : NSObject <NSCopying>

/**
 *
 */
@property (nonatomic) AVRational timebase;

/**
 *
 */
@property (nonatomic) AVCodecParameters *codecpar;

/**
 *
 */
@property (nonatomic, strong) YSVLCTrack *track;

/**
 *
 */
@property (nonatomic, strong) NSDictionary *metadata;

/**
 *
 */
@property (nonatomic, readonly) CMTimeRange timeRange;

/**
 *
 */
@property (nonatomic, readonly) CMTime scale;

/**
 *
 */
- (CMTime)convertTimeStamp:(CMTime)timeStamp;

/**
 *
 */
- (CMTime)convertDuration:(CMTime)duration;

/**
 *
 */
- (void)appendTimeRange:(CMTimeRange)timeRange;

/**
 *
 */
- (void)appendTimeLayout:(YSVLCTimeLayout *)timeLayout;

/**
 *
 */
- (void)fillToDescriptor:(YSVLCCodecDescriptor *)descriptor;

/**
 *
 */
- (BOOL)isEqualToDescriptor:(YSVLCCodecDescriptor *)descriptor;

/**
 *
 */
- (BOOL)isEqualCodecContextToDescriptor:(YSVLCCodecDescriptor *)descriptor;

@end
