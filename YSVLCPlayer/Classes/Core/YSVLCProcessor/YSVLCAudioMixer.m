//
//  YSVLCAudioMixer.m
//  YSVLCPlayer
//
//  Created by Single on 2018/11/29.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCAudioMixer.h"
#import "YSVLCFrame+Internal.h"
#import "YSVLCAudioMixerUnit.h"

@interface YSVLCAudioMixer ()

@property (nonatomic, readonly) CMTime startTime;
@property (nonatomic, strong, readonly) YSVLCAudioDescriptor *descriptor;
@property (nonatomic, strong, readonly) NSMutableDictionary<NSNumber *, YSVLCAudioMixerUnit *> *units;

@end

@implementation YSVLCAudioMixer

- (instancetype)initWithTracks:(NSArray<YSVLCTrack *> *)tracks weights:(NSArray<NSNumber *> *)weights
{
    if (self = [super init]) {
        self->_tracks = [tracks copy];
        self->_weights = [weights copy];
        self->_startTime = kCMTimeNegativeInfinity;
        self->_units = [NSMutableDictionary dictionary];
        for (YSVLCTrack *obj in self->_tracks) {
            [self->_units setObject:[[YSVLCAudioMixerUnit alloc] init] forKey:@(obj.index)];
        }
    }
    return self;
}

#pragma mark - Control

- (YSVLCAudioFrame *)putFrame:(YSVLCAudioFrame *)frame
{
    if (self->_tracks.count <= 1) {
        return frame;
    }
    if (CMTimeCompare(CMTimeAdd(frame.timeStamp, frame.duration), self->_startTime) <= 0) {
        [frame unlock];
        return nil;
    }
    if (!self->_descriptor) {
        self->_descriptor = frame.descriptor.copy;
    }
    NSAssert([self->_descriptor isEqualToDescriptor:frame.descriptor], @"Invalid Format.");
    NSAssert(self->_descriptor.format == AV_SAMPLE_FMT_FLTP, @"Invalid Format.");
    YSVLCAudioMixerUnit *unit = [self->_units objectForKey:@(frame.track.index)];
    BOOL ret = [unit putFrame:frame];
    [frame unlock];
    if (ret) {
        return [self mixForPutFrame];
    }
    return nil;
}

- (YSVLCAudioFrame *)finish
{
    if (self->_tracks.count <= 1) {
        return nil;
    }
    return [self mixForFinish];
}

- (YSVLCCapacity)capacity
{
    __block YSVLCCapacity capacity = YSVLCCapacityCreate();
    [self->_units enumerateKeysAndObjectsUsingBlock:^(NSNumber *key, YSVLCAudioMixerUnit *obj, BOOL *stop) {
        capacity = YSVLCCapacityMaximum(capacity, obj.capacity);
    }];
    return capacity;
}

- (void)flush
{
    [self->_units enumerateKeysAndObjectsUsingBlock:^(id key, YSVLCAudioMixerUnit *obj, BOOL *stop) {
        [obj flush];
    }];
    self->_startTime = kCMTimeNegativeInfinity;
}

#pragma mark - Mix

- (YSVLCAudioFrame *)mixForPutFrame
{
    __block CMTime start = kCMTimePositiveInfinity;
    __block CMTime end = kCMTimePositiveInfinity;
    __block CMTime maximumDuration = kCMTimeZero;
    [self->_units enumerateKeysAndObjectsUsingBlock:^(id key, YSVLCAudioMixerUnit *obj, BOOL *stop) {
        if (CMTIMERANGE_IS_INVALID(obj.timeRange)) {
            return;
        }
        start = CMTimeMinimum(start, obj.timeRange.start);
        start = CMTimeMaximum(start, self->_startTime);
        end = CMTimeMinimum(end, CMTimeRangeGetEnd(obj.timeRange));
        maximumDuration = CMTimeMaximum(maximumDuration, obj.timeRange.duration);
    }];
    if (CMTimeCompare(maximumDuration, CMTimeMake(8, 100)) < 0) {
        return nil;
    }
    return [self mixWithRange:CMTimeRangeFromTimeToTime(start, end)];
}

- (YSVLCAudioFrame *)mixForFinish
{
    __block CMTime start = kCMTimePositiveInfinity;
    __block CMTime end = kCMTimeNegativeInfinity;
    [self->_units enumerateKeysAndObjectsUsingBlock:^(id key, YSVLCAudioMixerUnit *obj, BOOL *stop) {
        if (CMTIMERANGE_IS_INVALID(obj.timeRange)) {
            return;
        }
        start = CMTimeMinimum(start, obj.timeRange.start);
        start = CMTimeMaximum(start, self->_startTime);
        end = CMTimeMaximum(end, CMTimeRangeGetEnd(obj.timeRange));
    }];
    if (CMTimeCompare(CMTimeSubtract(end, start), kCMTimeZero) <= 0) {
        return nil;
    }
    YSVLCAudioFrame *frame = [self mixWithRange:CMTimeRangeFromTimeToTime(start, end)];
    [self->_units enumerateKeysAndObjectsUsingBlock:^(id key, YSVLCAudioMixerUnit *obj, BOOL *stop) {
        [obj flush];
    }];
    return frame;
}

- (YSVLCAudioFrame *)mixWithRange:(CMTimeRange)range
{
    if (CMTIMERANGE_IS_INVALID(range)) {
        return nil;
    }
    self->_startTime = CMTimeRangeGetEnd(range);
    
    NSArray<NSNumber *> *weights = self->_weights;
    if (weights.count != self->_tracks.count) {
        NSMutableArray *obj = [NSMutableArray array];
        for (int i = 0; i < self->_tracks.count; i++) {
            [obj addObject:@(1.0 / self->_tracks.count)];
        }
        weights = [obj copy];
    } else {
        Float64 sum = 0;
        for (NSNumber *obj in weights) {
            sum += obj.doubleValue;
        }
        NSMutableArray *obj = [NSMutableArray array];
        for (int i = 0; i < self->_tracks.count; i++) {
            [obj addObject:@(weights[i].doubleValue / sum)];
        }
        weights = [obj copy];
    }
    
    CMTime start = range.start;
    CMTime duration = range.duration;
    YSVLCAudioDescriptor *descriptor = self->_descriptor;
    int numberOfSamples = (int)CMTimeConvertScale(duration, descriptor.sampleRate, kCMTimeRoundingMethod_RoundTowardZero).value;
    YSVLCAudioFrame *ret = [YSVLCAudioFrame frameWithDescriptor:descriptor numberOfSamples:numberOfSamples];
    NSMutableDictionary *list = [NSMutableDictionary dictionary];
    for (YSVLCTrack *obj in self->_tracks) {
        NSArray *frames = [self->_units[@(obj.index)] framesToEndTime:CMTimeRangeGetEnd(range)];
        if (frames.count > 0) {
            [list setObject:frames forKey:@(obj.index)];
        }
    }
    NSMutableArray *discontinuous = [NSMutableArray array];
    for (int t = 0; t < self->_tracks.count; t++) {
        int lastEE = 0;
        for (YSVLCAudioFrame *obj in list[@(self->_tracks[t].index)]) {
            int s = (int)CMTimeConvertScale(CMTimeSubtract(obj.timeStamp, start), descriptor.sampleRate, kCMTimeRoundingMethod_RoundTowardZero).value;
            int e = s + obj.numberOfSamples;
            int ss = MAX(0, s);
            int ee = MIN(numberOfSamples, e);
            if (ss - lastEE != 0) {
                NSRange range = NSMakeRange(MIN(ss, lastEE), ABS(ss - lastEE));
                [discontinuous addObject:[NSValue valueWithRange:range]];
            }
            lastEE = ee;
            for (int i = ss; i < ee; i++) {
                for (int c = 0; c < descriptor.numberOfPlanes; c++) {
                    ((float *)ret.core->data[c])[i] += (((float *)obj.data[c])[i - s] * weights[t].floatValue);
                }
            }
        }
    }
    for (NSValue *obj in discontinuous) {
        NSRange range = obj.rangeValue;
        for (int c = 0; c < descriptor.numberOfPlanes; c++) {
            float value = 0;
            if (range.location > 0) {
                value += ((float *)ret.core->data[c])[range.location - 1] * 0.5;
            }
            if (NSMaxRange(range) < numberOfSamples - 1) {
                value += ((float *)ret.core->data[c])[NSMaxRange(range)] * 0.5;
            }
            for (int i = (int)range.location; i < NSMaxRange(range); i++) {
                ((float *)ret.core->data[c])[i] = value;
            }
        }
    }
    [list enumerateKeysAndObjectsUsingBlock:^(id key, NSArray *objs, BOOL *stop) {
        for (YSVLCAudioFrame *obj in objs) {
            [obj unlock];
        }
    }];
    [ret setCodecDescriptor:[[YSVLCCodecDescriptor alloc] init]];
    [ret fillWithTimeStamp:start decodeTimeStamp:start duration:duration];
    return ret;
}

@end
