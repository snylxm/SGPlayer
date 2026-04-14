//
//  YSVLCPlayerItem+Internal.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/25.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCPlayerItem.h"
#import "YSVLCProcessorOptions.h"
#import "YSVLCAudioDescriptor.h"
#import "YSVLCDemuxerOptions.h"
#import "YSVLCDecoderOptions.h"
#import "YSVLCCapacity.h"
#import "YSVLCFrame.h"

@protocol YSVLCPlayerItemDelegate;

/**
 *
 */
typedef NS_ENUM(NSUInteger, YSVLCPlayerItemState) {
    YSVLCPlayerItemStateNone     = 0,
    YSVLCPlayerItemStateOpening  = 1,
    YSVLCPlayerItemStateOpened   = 2,
    YSVLCPlayerItemStateReading  = 3,
    YSVLCPlayerItemStateSeeking  = 4,
    YSVLCPlayerItemStateFinished = 5,
    YSVLCPlayerItemStateClosed   = 6,
    YSVLCPlayerItemStateFailed   = 7,
};

@interface YSVLCPlayerItem ()

/**
 *
 */
@property (nonatomic, copy) YSVLCDemuxerOptions *demuxerOptions;

/**
 *
 */
@property (nonatomic, copy) YSVLCDecoderOptions *decoderOptions;

/**
 *
 */
@property (nonatomic, copy) YSVLCProcessorOptions *processorOptions;

/**
 *
 */
@property (nonatomic, weak) id<YSVLCPlayerItemDelegate> delegate;

/**
 *
 */
@property (nonatomic, readonly) YSVLCPlayerItemState state;

/**
 *
 */
- (BOOL)open;

/**
 *
 */
- (BOOL)start;

/**
 *
 */
- (BOOL)close;

/**
 *
 */
- (BOOL)seekable;

/**
 *
 */
- (BOOL)seekToTime:(CMTime)time;

/**
 *
 */
- (BOOL)seekToTime:(CMTime)time result:(YSVLCSeekResult)result;

/**
 *
 */
- (BOOL)seekToTime:(CMTime)time toleranceBefor:(CMTime)toleranceBefor toleranceAfter:(CMTime)toleranceAfter result:(YSVLCSeekResult)result;

/**
 *
 */
- (YSVLCCapacity)capacityWithType:(YSVLCMediaType)type;

/**
 *
 */
- (BOOL)isAvailable:(YSVLCMediaType)type;

/**
 *
 */
- (BOOL)isFinished:(YSVLCMediaType)type;

/**
 *
 */
- (__kindof YSVLCFrame *)copyAudioFrame:(YSVLCTimeReader)timeReader;
- (__kindof YSVLCFrame *)copyVideoFrame:(YSVLCTimeReader)timeReader;

@end

@protocol YSVLCPlayerItemDelegate <NSObject>

/**
 *
 */
- (void)playerItem:(YSVLCPlayerItem *)playerItem didChangeState:(YSVLCPlayerItemState)state;

/**
 *
 */
- (void)playerItem:(YSVLCPlayerItem *)playerItem didChangeCapacity:(YSVLCCapacity)capacity type:(YSVLCMediaType)type;

@end
