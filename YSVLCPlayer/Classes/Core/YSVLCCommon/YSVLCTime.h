//
//  YSVLCTime.h
//  YSVLCPlayer
//
//  Created by Single on 2018/6/13.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>

BOOL YSVLCCMTimeIsValid(CMTime time, BOOL infinity);

CMTime YSVLCCMTimeValidate(CMTime time, CMTime defaultTime, BOOL infinity);
CMTime YSVLCCMTimeMakeWithSeconds(Float64 seconds);
CMTime YSVLCCMTimeMultiply(CMTime time, CMTime multiplier);
CMTime YSVLCCMTimeDivide(CMTime time, CMTime divisor);
CMTime YSVLCCMTimeDivide(CMTime time, CMTime divisor);

CMTimeRange YSVLCCMTimeRangeFitting(CMTimeRange timeRange);
CMTimeRange YSVLCCMTimeRangeGetIntersection(CMTimeRange timeRange1, CMTimeRange timeRange2);
