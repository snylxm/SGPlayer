//
//  YSVLCDecodeLoop.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/19.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCDecodable.h"
#import "YSVLCCapacity.h"

@protocol YSVLCDecodeLoopDelegate;

/**
 *
 */
typedef NS_ENUM(NSUInteger, YSVLCDecodeLoopState) {
    YSVLCDecodeLoopStateNone     = 0,
    YSVLCDecodeLoopStateDecoding = 1,
    YSVLCDecodeLoopStateStalled  = 2,
    YSVLCDecodeLoopStatePaused   = 3,
    YSVLCDecodeLoopStateClosed   = 4,
};

@interface YSVLCDecodeLoop : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithDecoderClass:(Class)decoderClass;

/**
 *
 */
@property (nonatomic, weak) id<YSVLCDecodeLoopDelegate> delegate;

/**
 *
 */
@property (nonatomic, copy) YSVLCDecoderOptions *options;

/**
 *
 */
- (YSVLCDecodeLoopState)state;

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

/**
 *
 */
- (BOOL)finish:(NSArray<YSVLCTrack *> *)tracks;

/**
 *
 */
- (BOOL)putPacket:(YSVLCPacket *)packet;

@end

@protocol YSVLCDecodeLoopDelegate <NSObject>

/**
 *
 */
- (void)decodeLoop:(YSVLCDecodeLoop *)decodeLoop didChangeState:(YSVLCDecodeLoopState)state;

/**
 *
 */
- (void)decodeLoop:(YSVLCDecodeLoop *)decodeLoop didChangeCapacity:(YSVLCCapacity)capacity;

/**
 *
 */
- (void)decodeLoop:(YSVLCDecodeLoop *)decodeLoop didOutputFrames:(NSArray<__kindof YSVLCFrame *> *)frames needsDrop:(BOOL(^)(void))needsDrop;

@end
