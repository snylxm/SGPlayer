//
//  YSVLCDemuxable.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/9/25.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCDemuxerOptions.h"
#import "YSVLCPacket.h"

@protocol YSVLCDemuxableDelegate;

@protocol YSVLCDemuxable <NSObject>

/**
 *
 */
@property (nonatomic, copy) YSVLCDemuxerOptions *options;

/**
 *
 */
@property (nonatomic, weak) id<YSVLCDemuxableDelegate> delegate;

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
- (id<YSVLCDemuxable>)sharedDemuxer;

/**
 *
 */
- (NSError *)open;

/**
 *
 */
- (NSError *)close;

/**
 *
 */
- (NSError *)seekable;

/**
 *
 */
- (NSError *)seekToTime:(CMTime)time;

/**
 *
 */
- (NSError *)seekToTime:(CMTime)time toleranceBefor:(CMTime)toleranceBefor toleranceAfter:(CMTime)toleranceAfter;

/**
 *
 */
- (NSError *)nextPacket:(YSVLCPacket **)packet;

@end

@protocol YSVLCDemuxableDelegate <NSObject>

/**
 *
 */
- (BOOL)demuxableShouldAbortBlockingFunctions:(id<YSVLCDemuxable>)demuxable;

@end
