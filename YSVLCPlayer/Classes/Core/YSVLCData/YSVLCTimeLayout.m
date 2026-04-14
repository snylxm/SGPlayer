//
//  YSVLCTimeLayout.m
//  YSVLCPlayer
//
//  Created by Single on 2018/11/15.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCTimeLayout.h"

@implementation YSVLCTimeLayout

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCTimeLayout *obj = [[YSVLCTimeLayout alloc] init];
    obj->_scale = self->_scale;
    obj->_offset = self->_offset;
    return obj;
}

- (instancetype)initWithScale:(CMTime)scale
{
    if (self = [super init]) {
        self->_scale = YSVLCCMTimeValidate(scale, CMTimeMake(1, 1), NO);
        self->_offset = kCMTimeInvalid;
    }
    return self;
}

- (instancetype)initWithOffset:(CMTime)offset
{
    if (self = [super init]) {
        self->_scale = kCMTimeInvalid;
        self->_offset = YSVLCCMTimeValidate(offset, kCMTimeZero, NO);
    }
    return self;
}

- (CMTime)convertDuration:(CMTime)duration
{
    if (CMTIME_IS_NUMERIC(self->_scale)) {
        duration = YSVLCCMTimeMultiply(duration, self->_scale);
    }
    return duration;
}

- (CMTime)convertTimeStamp:(CMTime)timeStamp
{
    if (CMTIME_IS_NUMERIC(self->_scale)) {
        timeStamp = YSVLCCMTimeMultiply(timeStamp, self->_scale);
    }
    if (CMTIME_IS_NUMERIC(self->_offset)) {
        timeStamp = CMTimeAdd(timeStamp, self->_offset);
    }
    return timeStamp;
}

- (CMTime)reconvertTimeStamp:(CMTime)timeStamp
{
    if (CMTIME_IS_NUMERIC(self->_scale)) {
        timeStamp = YSVLCCMTimeDivide(timeStamp, self->_scale);
    }
    if (CMTIME_IS_NUMERIC(self->_offset)) {
        timeStamp = CMTimeSubtract(timeStamp, self->_offset);
    }
    return timeStamp;
}

- (BOOL)isEqualToTimeLayout:(YSVLCTimeLayout *)timeLayout
{
    if (!timeLayout) {
        return NO;
    }
    if (CMTimeCompare(timeLayout->_scale, self->_scale) != 0) {
        return NO;
    }
    if (CMTimeCompare(timeLayout->_offset, self->_offset) != 0) {
        return NO;
    }
    return YES;
}

@end
