//
//  YSVLCDefines.h
//  YSVLCPlayer
//
//  Created by Single on 2018/6/25.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>

#if defined(__cplusplus)
#define YSVLCPLAYER_EXTERN extern "C"
#else
#define YSVLCPLAYER_EXTERN extern
#endif

typedef NS_ENUM(NSUInteger, YSVLCMediaType) {
    YSVLCMediaTypeUnknown  = 0,
    YSVLCMediaTypeAudio    = 1,
    YSVLCMediaTypeVideo    = 2,
    YSVLCMediaTypeSubtitle = 3,
};

typedef NS_ENUM(NSUInteger, YSVLCPlayerState) {
    YSVLCPlayerStateNone      = 0,
    YSVLCPlayerStatePreparing = 1,
    YSVLCPlayerStateReady     = 2,
    YSVLCPlayerStateFailed    = 3,
};

typedef NS_OPTIONS(NSUInteger, YSVLCPlaybackState) {
    YSVLCPlaybackStateNone     = 0,
    YSVLCPlaybackStatePlaying  = 1 << 0,
    YSVLCPlaybackStateSeeking  = 1 << 1,
    YSVLCPlaybackStateFinished = 1 << 2,
};

typedef NS_ENUM(NSUInteger, YSVLCLoadingState) {
    YSVLCLoadingStateNone     = 0,
    YSVLCLoadingStatePlaybale = 1,
    YSVLCLoadingStateStalled  = 2,
    YSVLCLoadingStateFinished = 3,
};

typedef NS_OPTIONS(NSUInteger, YSVLCInfoAction) {
    YSVLCInfoActionNone          = 0,
    YSVLCInfoActionTimeCached    = 1 << 1,
    YSVLCInfoActionTimePlayback  = 1 << 2,
    YSVLCInfoActionTimeDuration  = 1 << 3,
    YSVLCInfoActionTime          = YSVLCInfoActionTimeCached | YSVLCInfoActionTimePlayback | YSVLCInfoActionTimeDuration,
    YSVLCInfoActionStatePlayer   = 1 << 4,
    YSVLCInfoActionStateLoading  = 1 << 5,
    YSVLCInfoActionStatePlayback = 1 << 6,
    YSVLCInfoActionState         = YSVLCInfoActionStatePlayer | YSVLCInfoActionStateLoading | YSVLCInfoActionStatePlayback,
};

typedef struct {
    int num;
    int den;
} YSVLCRational;

typedef struct {
    CMTime cached;
    CMTime playback;
    CMTime duration;
} YSVLCTimeInfo;

typedef struct {
    YSVLCPlayerState player;
    YSVLCLoadingState loading;
    YSVLCPlaybackState playback;
} YSVLCStateInfo;

@class YSVLCPlayer;

typedef void (^YSVLCBlock)(void);
typedef void (^YSVLCHandler)(YSVLCPlayer *player);
typedef BOOL (^YSVLCTimeReader)(CMTime *desire, BOOL *drop);
typedef void (^YSVLCSeekResult)(CMTime time, NSError *error);
