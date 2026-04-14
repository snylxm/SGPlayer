//
//  YSVLCFrameReader.h
//  YSVLCPlayer
//
//  Created by Single on 2019/11/12.
//  Copyright © 2019 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCDemuxerOptions.h"
#import "YSVLCDecoderOptions.h"
#import "YSVLCAsset.h"
#import "YSVLCFrame.h"

@protocol YSVLCFrameReaderDelegate;

@interface YSVLCFrameReader : NSObject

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
@property (nonatomic, weak) id<YSVLCFrameReaderDelegate> delegate;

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
- (NSError *)selectTracks:(NSArray<YSVLCTrack *> *)tracks;

/**
 *
 */
- (NSError *)nextFrame:(__kindof YSVLCFrame **)frame;

@end

@protocol YSVLCFrameReaderDelegate <NSObject>

/**
 *
 */
- (BOOL)frameReaderShouldAbortBlockingFunctions:(YSVLCFrameReader *)frameReader;

@end
