//
//  YSVLCRenderer+Internal.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/11/1.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCClock.h"
#import "YSVLCDefines.h"

@protocol YSVLCClockDelegate;

@interface YSVLCClock ()

/**
 *
 */
@property (nonatomic, weak) id<YSVLCClockDelegate> delegate;

/**
 *
 */
@property (nonatomic) Float64 rate;

/**
 *
 */
@property (nonatomic, readonly) CMTime currentTime;

/**
 *
 */
- (void)setAudioTime:(CMTime)time running:(BOOL)running;

/**
 *
 */
- (void)setVideoTime:(CMTime)time;

/**
 *
 */
- (BOOL)open;

/**
 *
 */
- (BOOL)close;

/**
 *
 */
- (BOOL)pause;

/**
 *
 */
- (BOOL)resume;

/**
 *
 */
- (BOOL)flush;

@end

@protocol YSVLCClockDelegate <NSObject>

/**
 *
 */
- (void)clock:(YSVLCClock *)clock didChcnageCurrentTime:(CMTime)currentTime;

@end
