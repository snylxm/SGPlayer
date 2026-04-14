//
//  YSVLCExtractingDemuxer.h
//  YSVLCPlayer
//
//  Created by Single on 2018/11/14.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCDemuxable.h"

@interface YSVLCExtractingDemuxer : NSObject <YSVLCDemuxable>

/**
 *
 */
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithDemuxable:(id<YSVLCDemuxable>)demuxable index:(NSInteger)index timeRange:(CMTimeRange)timeRange scale:(CMTime)scale;

/**
 *
 */
@property (nonatomic, strong, readonly) id<YSVLCDemuxable> demuxable;

/**
 *
 */
@property (nonatomic, readonly) NSInteger index;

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
@property (nonatomic) BOOL overgop;

@end
