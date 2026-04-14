//
//  YSVLCTime.m
//  YSVLCPlayer
//
//  Created by Single on 2018/6/13.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCTime.h"
#import "YSVLCFFmpeg.h"

BOOL YSVLCCMTimeIsValid(CMTime time, BOOL infinity)
{
    return
    CMTIME_IS_VALID(time) &&
    (infinity || (!CMTIME_IS_NEGATIVE_INFINITY(time) &&
                  !CMTIME_IS_POSITIVE_INFINITY(time)));
}

CMTime YSVLCCMTimeValidate(CMTime time, CMTime defaultTime, BOOL infinity)
{
    if (YSVLCCMTimeIsValid(time, infinity)) {
        return time;
    }
    NSCAssert(YSVLCCMTimeIsValid(defaultTime, infinity), @"Invalid Default Time.");
    return defaultTime;
}

CMTime YSVLCCMTimeMakeWithSeconds(Float64 seconds)
{
    return CMTimeMakeWithSeconds(seconds, AV_TIME_BASE);
}

CMTime YSVLCCMTimeMultiply(CMTime time, CMTime multiplier)
{
    int64_t maxV = ABS(time.value == 0 ? INT64_MAX : INT64_MAX / time.value);
    int32_t maxT = ABS(time.timescale == 0 ? INT32_MAX : INT32_MAX / time.timescale);
    if (multiplier.value > maxV || multiplier.value < -maxV || multiplier.timescale > maxT || multiplier.timescale < -maxT) {
        return CMTimeMultiplyByFloat64(time, CMTimeGetSeconds(multiplier));
    }
    return CMTimeMake(time.value * multiplier.value, time.timescale * multiplier.timescale);
}

CMTime YSVLCCMTimeDivide(CMTime time, CMTime divisor)
{
    int64_t maxV = ABS(time.value == 0 ? INT64_MAX : INT64_MAX / time.value);
    int32_t maxT = ABS(time.timescale == 0 ? INT32_MAX : INT32_MAX / time.timescale);
    if (divisor.timescale > maxV || divisor.timescale < -maxV || divisor.value > maxT || divisor.value < -maxT) {
        return CMTimeMultiplyByFloat64(time, 1.0 / CMTimeGetSeconds(divisor));
    }
    return CMTimeMake(time.value * divisor.timescale, time.timescale * (int32_t)divisor.value);
}

CMTimeRange YSVLCCMTimeRangeFitting(CMTimeRange timeRange)
{
    return CMTimeRangeMake(YSVLCCMTimeValidate(timeRange.start, kCMTimeNegativeInfinity, YES),
                           YSVLCCMTimeValidate(timeRange.duration, kCMTimePositiveInfinity, YES));
}

CMTimeRange YSVLCCMTimeRangeGetIntersection(CMTimeRange timeRange1, CMTimeRange timeRange2)
{
    CMTime start1 = YSVLCCMTimeValidate(timeRange1.start, kCMTimeNegativeInfinity, YES);
    CMTime start2 = YSVLCCMTimeValidate(timeRange2.start, kCMTimeNegativeInfinity, YES);
    CMTime end1 = YSVLCCMTimeValidate(CMTimeRangeGetEnd(timeRange1), kCMTimePositiveInfinity, YES);
    CMTime end2 = YSVLCCMTimeValidate(CMTimeRangeGetEnd(timeRange2), kCMTimePositiveInfinity, YES);
    return CMTimeRangeFromTimeToTime(CMTimeMaximum(start1, start2), CMTimeMinimum(end1, end2));
}
