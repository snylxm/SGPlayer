//
//  YSVLCFrameOutput.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/22.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCDemuxerOptions.h"
#import "YSVLCDecoderOptions.h"
#import "YSVLCCapacity.h"
#import "YSVLCAsset.h"
#import "YSVLCFrame.h"

@protocol YSVLCFrameOutputDelegate;

/**
 *
 */
typedef NS_ENUM(NSUInteger, YSVLCFrameOutputState) {
    YSVLCFrameOutputStateNone     = 0,
    YSVLCFrameOutputStateOpening  = 1,
    YSVLCFrameOutputStateOpened   = 2,
    YSVLCFrameOutputStateReading  = 3,
    YSVLCFrameOutputStateSeeking  = 4,
    YSVLCFrameOutputStateFinished = 5,
    YSVLCFrameOutputStateClosed   = 6,
    YSVLCFrameOutputStateFailed   = 7,
};

@interface YSVLCFrameOutput : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithAsset:(YSVLCAsset *)asset;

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
@property (nonatomic, weak) id<YSVLCFrameOutputDelegate> delegate;

/**
 *
 */
@property (nonatomic, readonly) YSVLCFrameOutputState state;

/**
 *
 */
@property (nonatomic, copy, readonly) NSError *error;

/**
 *
 */
@property (nonatomic, copy, readonly) NSArray<YSVLCTrack *> *tracks;

/**
 *
 */
@property (nonatomic, copy, readonly) NSArray<YSVLCTrack *> *selectedTracks;

/**
 *
 */
@property (nonatomic, copy, readonly) NSDictionary *metadata;

/**
 *
 */
@property (nonatomic, readonly) CMTime duration;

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
- (BOOL)pause:(YSVLCMediaType)type;

/**
 *
 */
- (BOOL)resume:(YSVLCMediaType)type;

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
- (BOOL)selectTracks:(NSArray<YSVLCTrack *> *)tracks;

/**
 *
 */
- (YSVLCCapacity)capacityWithType:(YSVLCMediaType)type;

@end

@protocol YSVLCFrameOutputDelegate <NSObject>

/**
 *
 */
- (void)frameOutput:(YSVLCFrameOutput *)frameOutput didChangeState:(YSVLCFrameOutputState)state;

/**
 *
 */
- (void)frameOutput:(YSVLCFrameOutput *)frameOutput didChangeCapacity:(YSVLCCapacity)capacity type:(YSVLCMediaType)type;

/**
 *
 */
- (void)frameOutput:(YSVLCFrameOutput *)frameOutput didOutputFrames:(NSArray<__kindof YSVLCFrame *> *)frames needsDrop:(BOOL(^)(void))needsDrop;

@end
