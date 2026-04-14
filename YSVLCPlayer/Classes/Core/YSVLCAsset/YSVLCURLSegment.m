//
//  YSVLCURLSegment.m
//  YSVLCPlayer
//
//  Created by Single on 2018/11/14.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCURLSegment.h"
#import "YSVLCSegment+Internal.h"
#import "YSVLCExtractingDemuxer.h"
#import "YSVLCURLDemuxer.h"
#import "YSVLCTime.h"

@implementation YSVLCURLSegment

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCURLSegment *obj = [super copyWithZone:zone];
    obj->_URL = [self->_URL copy];
    obj->_index = self->_index;
    obj->_timeRange = self->_timeRange;
    obj->_scale = self->_scale;
    return obj;
}

- (instancetype)initWithURL:(NSURL *)URL index:(NSInteger)index timeRange:(CMTimeRange)timeRange scale:(CMTime)scale
{
    scale = YSVLCCMTimeValidate(scale, CMTimeMake(1, 1), NO);
    NSAssert(CMTimeCompare(scale, CMTimeMake(1, 10)) >= 0, @"Invalid Scale.");
    NSAssert(CMTimeCompare(scale, CMTimeMake(10, 1)) <= 0, @"Invalid Scale.");
    if (self = [super init]) {
        self->_URL = [URL copy];
        self->_index = index;
        self->_timeRange = timeRange;
        self->_scale = scale;
    }
    return self;
}

- (NSString *)sharedDemuxerKey
{
    return self->_URL.isFileURL ? self->_URL.path : self->_URL.absoluteString;
}

- (id<YSVLCDemuxable>)newDemuxer
{
    return [self newDemuxerWithSharedDemuxer:nil];
}

- (id<YSVLCDemuxable>)newDemuxerWithSharedDemuxer:(id<YSVLCDemuxable>)demuxer
{
    if (!demuxer) {
        demuxer = [[YSVLCURLDemuxer alloc] initWithURL:self->_URL];
    }
    YSVLCExtractingDemuxer *obj = [[YSVLCExtractingDemuxer alloc] initWithDemuxable:demuxer index:self->_index timeRange:self->_timeRange scale:self->_scale];
    return obj;
}

@end
