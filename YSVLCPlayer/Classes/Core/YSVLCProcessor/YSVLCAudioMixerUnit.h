//
//  YSVLCAudioMixerUnit.h
//  YSVLCPlayer
//
//  Created by Single on 2018/11/29.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCAudioFrame.h"
#import "YSVLCCapacity.h"

@interface YSVLCAudioMixerUnit : NSObject

/**
 *
 */
@property (nonatomic, readonly) CMTimeRange timeRange;

/**
 *
 */
- (BOOL)putFrame:(YSVLCAudioFrame *)frame;

/**
 *
 */
- (NSArray<YSVLCAudioFrame *> *)framesToEndTime:(CMTime)endTime;

/**
 *
 */
- (YSVLCCapacity)capacity;

/**
 *
 */
- (void)flush;

@end
