//
//  YSVLCSegment.m
//  YSVLCPlayer
//
//  Created by Single on 2018/11/14.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCSegment.h"
#import "YSVLCSegment+Internal.h"
#import "YSVLCPaddingSegment.h"
#import "YSVLCURLSegment.h"

@implementation YSVLCSegment

+ (instancetype)segmentWithDuration:(CMTime)duration
{
    return [[YSVLCPaddingSegment alloc] initWithDuration:duration];
}

+ (instancetype)segmentWithURL:(NSURL *)URL index:(NSInteger)index
{
    return [[YSVLCURLSegment alloc] initWithURL:URL index:index timeRange:kCMTimeRangeInvalid scale:kCMTimeInvalid];
}

+ (instancetype)segmentWithURL:(NSURL *)URL index:(NSInteger)index timeRange:(CMTimeRange)timeRange scale:(CMTime)scale
{
    return [[YSVLCURLSegment alloc] initWithURL:URL index:index timeRange:timeRange scale:scale];
}

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCSegment *obj = [[self.class alloc] init];
    return obj;
}

- (NSString *)sharedDemuxerKey
{
    NSAssert(NO, @"Subclass only.");
    return nil;
}

- (id<YSVLCDemuxable>)newDemuxer
{
    NSAssert(NO, @"Subclass only.");
    return nil;
}

- (id<YSVLCDemuxable>)newDemuxerWithSharedDemuxer:(id<YSVLCDemuxable>)demuxer
{
    NSAssert(NO, @"Subclass only.");
    return nil;
}

@end
