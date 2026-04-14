//
//  YSVLCCodecDescriptor.m
//  YSVLCPlayer
//
//  Created by Single on 2018/11/15.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCCodecDescriptor.h"

@interface YSVLCCodecDescriptor ()

@property (nonatomic, copy, readonly) NSArray<YSVLCTimeLayout *> *timeLayouts;

@end

@implementation YSVLCCodecDescriptor

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCCodecDescriptor *obj = [[YSVLCCodecDescriptor alloc] init];
    [self fillToDescriptor:obj];
    return obj;
}

- (instancetype)init
{
    if (self = [super init]) {
        self->_scale = CMTimeMake(1, 1);
        self->_timebase = AV_TIME_BASE_Q;
        self->_timeRange = CMTimeRangeMake(kCMTimeNegativeInfinity, kCMTimePositiveInfinity);
    }
    return self;
}

- (void)appendTimeLayout:(YSVLCTimeLayout *)timeLayout
{
    NSMutableArray *timeLayouts = [NSMutableArray arrayWithArray:self->_timeLayouts];
    [timeLayouts addObject:timeLayout];
    CMTime scale = CMTimeMake(1, 1);
    for (YSVLCTimeLayout *obj in timeLayouts) {
        if (CMTIME_IS_NUMERIC(obj.scale)) {
            scale = YSVLCCMTimeMultiply(scale, obj.scale);
        }
    }
    self->_scale = scale;
    self->_timeLayouts = timeLayouts;
    self->_timeRange = CMTimeRangeMake([timeLayout convertTimeStamp:self->_timeRange.start],
                                       [timeLayout convertDuration:self->_timeRange.duration]);
}

- (void)appendTimeRange:(CMTimeRange)timeRange
{
    for (YSVLCTimeLayout *obj in self->_timeLayouts) {
        timeRange = CMTimeRangeMake([obj convertTimeStamp:timeRange.start],
                                    [obj convertDuration:timeRange.duration]);
    }
    self->_timeRange = YSVLCCMTimeRangeGetIntersection(self->_timeRange, timeRange);
}
- (CMTime)convertDuration:(CMTime)duration
{
    for (YSVLCTimeLayout *obj in self->_timeLayouts) {
        duration = [obj convertDuration:duration];
    }
    return duration;
}

- (CMTime)convertTimeStamp:(CMTime)timeStamp
{
    for (YSVLCTimeLayout *obj in self->_timeLayouts) {
        timeStamp = [obj convertTimeStamp:timeStamp];
    }
    return timeStamp;
}

- (void)fillToDescriptor:(YSVLCCodecDescriptor *)descriptor
{
    descriptor->_track = self->_track;
    descriptor->_scale = self->_scale;
    descriptor->_metadata = self->_metadata;
    descriptor->_timebase = self->_timebase;
    descriptor->_codecpar = self->_codecpar;
    descriptor->_timeRange = self->_timeRange;
    descriptor->_timeLayouts = [self->_timeLayouts copy];
}

- (BOOL)isEqualToDescriptor:(YSVLCCodecDescriptor *)descriptor
{
    if (![self isEqualCodecContextToDescriptor:descriptor]) {
        return NO;
    }
    if (!CMTimeRangeEqual(descriptor->_timeRange, self->_timeRange)) {
        return NO;
    }
    if (descriptor->_timeLayouts.count != self->_timeLayouts.count) {
        return NO;
    }
    for (int i = 0; i < descriptor->_timeLayouts.count; i++) {
        YSVLCTimeLayout *t1 = [descriptor->_timeLayouts objectAtIndex:i];
        YSVLCTimeLayout *t2 = [self->_timeLayouts objectAtIndex:i];
        if (![t1 isEqualToTimeLayout:t2]) {
            return NO;
        }
    }
    return YES;
}

- (BOOL)isEqualCodecContextToDescriptor:(YSVLCCodecDescriptor *)descriptor
{
    if (!descriptor) {
        return NO;
    }
    if (descriptor->_track != self->_track) {
        return NO;
    }
    if (descriptor->_codecpar != self->_codecpar) {
        return NO;
    }
    if (av_cmp_q(descriptor->_timebase, self->_timebase) != 0) {
        return NO;
    }
    return YES;
}

@end
