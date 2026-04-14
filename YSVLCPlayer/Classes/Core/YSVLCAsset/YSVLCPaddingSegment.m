//
//  YSVLCPaddingSegment.m
//  YSVLCPlayer
//
//  Created by Single on 2019/9/19.
//  Copyright © 2019 single. All rights reserved.
//

#import "YSVLCPaddingSegment.h"
#import "YSVLCSegment+Internal.h"
#import "YSVLCPaddingDemuxer.h"

@implementation YSVLCPaddingSegment

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCPaddingSegment *obj = [super copyWithZone:zone];
    obj->_duration = self->_duration;
    return obj;
}

- (instancetype)initWithDuration:(CMTime)duration
{
    if (self = [super init]) {
        self->_duration = duration;
    }
    return self;
}

- (NSString *)sharedDemuxerKey
{
    return nil;
}

- (id<YSVLCDemuxable>)newDemuxer
{
    return [[YSVLCPaddingDemuxer alloc] initWithDuration:self->_duration];
}

- (id<YSVLCDemuxable>)newDemuxerWithSharedDemuxer:(id<YSVLCDemuxable>)demuxer
{
    return [self newDemuxer];
}

@end
