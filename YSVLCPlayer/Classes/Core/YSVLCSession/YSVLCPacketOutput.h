//
//  YSVLCURLSource.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/16.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCDemuxerOptions.h"
#import "YSVLCPacket.h"
#import "YSVLCAsset.h"

@protocol YSVLCPacketOutputDelegate;

/**
 *
 */
typedef NS_ENUM(NSUInteger, YSVLCPacketOutputState) {
    YSVLCPacketOutputStateNone     = 0,
    YSVLCPacketOutputStateOpening  = 1,
    YSVLCPacketOutputStateOpened   = 2,
    YSVLCPacketOutputStateReading  = 3,
    YSVLCPacketOutputStatePaused   = 4,
    YSVLCPacketOutputStateSeeking  = 5,
    YSVLCPacketOutputStateFinished = 6,
    YSVLCPacketOutputStateClosed   = 7,
    YSVLCPacketOutputStateFailed   = 8,
};

@interface YSVLCPacketOutput : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithAsset:(YSVLCAsset *)asset;

/**
 *
 */
@property (nonatomic, copy) YSVLCDemuxerOptions *options;

/**
 *
 */
@property (nonatomic, weak) id<YSVLCPacketOutputDelegate> delegate;

/**
 *
 */
@property (nonatomic, readonly) YSVLCPacketOutputState state;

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
@property (nonatomic, copy, readonly) NSArray<YSVLCTrack *> *finishedTracks;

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

@end

@protocol YSVLCPacketOutputDelegate <NSObject>

/**
 *
 */
- (void)packetOutput:(YSVLCPacketOutput *)packetOutput didChangeState:(YSVLCPacketOutputState)state;

/**
 *
 */
- (void)packetOutput:(YSVLCPacketOutput *)packetOutput didOutputPacket:(YSVLCPacket *)packet;

@end
