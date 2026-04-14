//
//  YSVLCAudioMixerUnit.m
//  YSVLCPlayer
//
//  Created by Single on 2018/11/29.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCAudioMixerUnit.h"

@interface YSVLCAudioMixerUnit ()

{
    YSVLCCapacity _capacity;
}

@property (nonatomic, strong, readonly) NSMutableArray<YSVLCAudioFrame *> *frames;

@end

@implementation YSVLCAudioMixerUnit

- (instancetype)init
{
    if (self = [super init]) {
        [self flush];
    }
    return self;
}

- (void)dealloc
{
    for (YSVLCAudioFrame *obj in self->_frames) {
        [obj unlock];
    }
}

#pragma mark - Control

- (BOOL)putFrame:(YSVLCAudioFrame *)frame
{
    if (CMTIMERANGE_IS_VALID(self->_timeRange) &&
        CMTimeCompare(CMTimeAdd(frame.timeStamp, frame.duration), CMTimeRangeGetEnd(self->_timeRange)) <= 0) {
        return NO;
    }
    [frame lock];
    [self->_frames addObject:frame];
    [self updateTimeRange];
    return YES;
}

- (NSArray<YSVLCAudioFrame *> *)framesToEndTime:(CMTime)endTime
{
    NSMutableArray<YSVLCAudioFrame *> *ret = [NSMutableArray array];
    NSMutableArray<YSVLCAudioFrame *> *remove = [NSMutableArray array];
    for (YSVLCAudioFrame *obj in self->_frames) {
        if (CMTimeCompare(obj.timeStamp, endTime) < 0) {
            [obj lock];
            [ret addObject:obj];
        }
        if (CMTimeCompare(CMTimeAdd(obj.timeStamp, obj.duration), endTime) <= 0) {
            [obj unlock];
            [remove addObject:obj];
        }
    }
    [self->_frames removeObjectsInArray:remove];
    [self updateTimeRange];
    return [ret copy];
}

- (YSVLCCapacity)capacity
{
    return self->_capacity;
}

- (void)flush
{
    for (YSVLCAudioFrame *obj in self->_frames) {
        [obj unlock];
    }
    self->_capacity = YSVLCCapacityCreate();
    self->_frames = [NSMutableArray array];
    self->_timeRange = kCMTimeRangeInvalid;
}

#pragma mark - Internal

- (void)updateTimeRange
{
    self->_capacity.count = (int)self->_frames.count;
    if (self->_frames.count == 0) {
        self->_timeRange = kCMTimeRangeInvalid;
    } else {
        CMTime start = self->_frames.firstObject.timeStamp;
        CMTime end = CMTimeAdd(self->_frames.lastObject.timeStamp, self->_frames.lastObject.duration);
        self->_timeRange = CMTimeRangeFromTimeToTime(start, end);
    }
}

@end
