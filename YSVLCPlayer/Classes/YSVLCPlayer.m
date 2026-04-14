//
//  YSVLCPlayer.m
//  YSVLCPlayer
//
//  Created by Single on 03/01/2017.
//  Copyright © 2017 single. All rights reserved.
//

#import "YSVLCPlayer.h"
#import <AVFoundation/AVFoundation.h>
#import "YSVLCPlayerItem+Internal.h"
#import "YSVLCRenderer+Internal.h"
#import "YSVLCActivity.h"
#import "YSVLCMacro.h"
#import "YSVLCLock.h"

#if YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV
#import <UIKit/UIKit.h>
#endif

NSString * const YSVLCPlayerTimeInfoUserInfoKey   = @"YSVLCPlayerTimeInfoUserInfoKey";
NSString * const YSVLCPlayerStateInfoUserInfoKey  = @"YSVLCPlayerStateInfoUserInfoKey";
NSString * const YSVLCPlayerInfoActionUserInfoKey = @"YSVLCPlayerInfoActionUserInfoKey";
NSNotificationName const YSVLCPlayerDidChangeInfosNotification = @"YSVLCPlayerDidChangeInfosNotification";

@interface YSVLCPlayer () <YSVLCClockDelegate, YSVLCRenderableDelegate, YSVLCPlayerItemDelegate>

{
    struct {
        BOOL playing;
        BOOL audioFinished;
        BOOL videoFinished;
        BOOL audioAvailable;
        BOOL videoAvailable;
        NSError *error;
        NSUInteger seekingIndex;
        YSVLCTimeInfo timeInfo;
        YSVLCStateInfo stateInfo;
        YSVLCInfoAction additionalAction;
        NSTimeInterval lastNotificationTime;
    } _flags;
}

@property (nonatomic, strong, readonly) NSLock *lock;
@property (nonatomic, strong, readonly) YSVLCClock *clock;
@property (nonatomic, strong, readonly) YSVLCPlayerItem *currentItem;
@property (nonatomic, strong, readonly) YSVLCAudioRenderer *audioRenderer;
@property (nonatomic, strong, readonly) YSVLCVideoRenderer *videoRenderer;

@end

@implementation YSVLCPlayer

@synthesize rate = _rate;
@synthesize clock = _clock;
@synthesize currentItem = _currentItem;
@synthesize audioRenderer = _audioRenderer;
@synthesize videoRenderer = _videoRenderer;

- (instancetype)init
{
    if (self = [super init]) {
        [self stop];
        self->_options = [YSVLCOptions sharedOptions].copy;
        self->_rate = 1.0;
        self->_lock = [[NSLock alloc] init];
        self->_clock = [[YSVLCClock alloc] init];
        self->_clock.delegate = self;
        self->_audioRenderer = [[YSVLCAudioRenderer alloc] initWithClock:self->_clock];
        self->_audioRenderer.delegate = self;
        self->_videoRenderer = [[YSVLCVideoRenderer alloc] initWithClock:self->_clock];
        self->_videoRenderer.delegate = self;
        self->_actionMask = YSVLCInfoActionNone;
        self->_minimumTimeInfoInterval = 1.0;
        self->_notificationQueue = [NSOperationQueue mainQueue];
#if YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV
        self->_pausesWhenInterrupted = YES;
        self->_pausesWhenEnteredBackground = NO;
        self->_pausesWhenEnteredBackgroundIfNoAudioTrack = YES;
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(interruptionHandler:) name:AVAudioSessionInterruptionNotification object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(enterBackgroundHandler:) name:UIApplicationDidEnterBackgroundNotification object:nil];
#endif
    }
    return self;
}

- (void)dealloc
{
#if YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV
    [[NSNotificationCenter defaultCenter] removeObserver:self];
#endif
    [YSVLCActivity removeTarget:self];
    [self->_currentItem close];
    [self->_clock close];
    [self->_audioRenderer close];
    [self->_videoRenderer close];
}

#pragma mark - Info

- (YSVLCBlock)setPlayerState:(YSVLCPlayerState)state action:(YSVLCInfoAction *)action
{
    if (self->_flags.stateInfo.player == state) {
        return ^{};
    }
    *action |= YSVLCInfoActionStatePlayer;
    self->_flags.stateInfo.player = state;
    return ^{
        if (state == YSVLCPlayerStateReady) {
            if (self->_readyHandler) {
                self->_readyHandler(self);
            }
            if (self->_wantsToPlay) {
                [self play];
            }
        }
    };
}

- (YSVLCBlock)setPlaybackState:(YSVLCInfoAction *)action
{
    YSVLCPlaybackState state = 0;
    if (self->_flags.playing) {
        state |= YSVLCPlaybackStatePlaying;
    }
    if (self->_flags.seekingIndex > 0) {
        state |= YSVLCPlaybackStateSeeking;
    }
    if (self->_flags.stateInfo.player == YSVLCPlayerStateReady &&
        (!self->_flags.audioAvailable || self->_flags.audioFinished) &&
        (!self->_flags.videoAvailable || self->_flags.videoFinished)) {
        state |= YSVLCPlaybackStateFinished;
    }
    if (self->_flags.stateInfo.playback == state) {
        return ^{};
    }
    *action |= YSVLCInfoActionStatePlayback;
    self->_flags.stateInfo.playback = state;
    YSVLCBlock b1 = ^{};
    if (state & YSVLCPlaybackStateFinished) {
        [self setCachedDuration:kCMTimeZero action:action];
        [self setPlaybackTime:self->_flags.timeInfo.duration action:action];
    }
    if (state & YSVLCPlaybackStateFinished) {
        b1 = ^{
            [self->_clock pause];
            [self->_audioRenderer finish];
            [self->_videoRenderer finish];
        };
    } else if (state & YSVLCPlaybackStatePlaying) {
        b1 = ^{
            [self->_clock resume];
            [self->_audioRenderer resume];
            [self->_videoRenderer resume];
        };
    } else {
        b1 = ^{
            [self->_clock pause];
            [self->_audioRenderer pause];
            [self->_videoRenderer pause];
        };
    }
    return b1;
}

- (YSVLCBlock)setLoadingState:(YSVLCLoadingState)state action:(YSVLCInfoAction *)action
{
    if (self->_flags.stateInfo.loading == state) {
        return ^{};
    }
    *action |= YSVLCInfoActionStateLoading;
    self->_flags.stateInfo.loading = state;
    return ^{};
}

- (void)setPlaybackTime:(CMTime)time action:(YSVLCInfoAction *)action
{
    if (CMTimeCompare(self->_flags.timeInfo.playback, time) == 0) {
        return;
    }
    *action |= YSVLCInfoActionTimePlayback;
    self->_flags.timeInfo.playback = time;
}

- (void)setDuration:(CMTime)duration action:(YSVLCInfoAction *)action
{
    if (CMTimeCompare(self->_flags.timeInfo.duration, duration) == 0) {
        return;
    }
    *action |= YSVLCInfoActionTimeDuration;
    self->_flags.timeInfo.duration = duration;
}

- (void)setCachedDuration:(CMTime)duration action:(YSVLCInfoAction *)action
{
    if (CMTimeCompare(self->_flags.timeInfo.cached, duration) == 0) {
        return;
    }
    *action |= YSVLCInfoActionTimeCached;
    self->_flags.timeInfo.cached = duration;
}

#pragma mark - Setter & Getter

- (NSError *)error
{
    NSError *error;
    [self stateInfo:nil timeInfo:nil error:&error];
    return error;
}

- (YSVLCTimeInfo)timeInfo
{
    YSVLCTimeInfo timeInfo;
    [self stateInfo:nil timeInfo:&timeInfo error:nil];
    return timeInfo;
}

- (YSVLCStateInfo)sstateInfo
{
    YSVLCStateInfo stateInfo;
    [self stateInfo:&stateInfo timeInfo:nil error:nil];
    return stateInfo;
}

- (BOOL)stateInfo:(YSVLCStateInfo *)stateInfo timeInfo:(YSVLCTimeInfo *)timeInfo error:(NSError **)error
{
    __block NSError *err = nil;
    YSVLCLockEXE00(self->_lock, ^{
        if (stateInfo) {
            *stateInfo = self->_flags.stateInfo;
        }
        if (timeInfo) {
            *timeInfo = self->_flags.timeInfo;
        }
        err = self->_flags.error;
    });
    if (error) {
        *error = err;
    }
    return YES;
}

- (YSVLCPlayerItem *)currentItem
{
    __block YSVLCPlayerItem *ret = nil;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_currentItem;
    });
    return ret;
}

- (void)setRate:(Float64)rate
{
    YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_rate != rate;
    }, ^YSVLCBlock {
        self->_rate = rate;
        return nil;
    }, ^BOOL(YSVLCBlock block) {
        self->_clock.rate = rate;
        self->_audioRenderer.rate = rate;
        self->_videoRenderer.rate = rate;
        return YES;
    });
}

- (Float64)rate
{
    __block Float64 ret = 1.0;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_rate;
    });
    return ret;
}

- (YSVLCClock *)clock
{
    __block YSVLCClock *ret = nil;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_clock;
    });
    return ret;
}

- (YSVLCAudioRenderer *)audioRenderer
{
    __block YSVLCAudioRenderer *ret = nil;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_audioRenderer;
    });
    return ret;
}

- (YSVLCVideoRenderer *)videoRenderer
{
    __block YSVLCVideoRenderer *ret = nil;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_videoRenderer;
    });
    return ret;
}

#pragma mark - Item

- (BOOL)replaceWithURL:(NSURL *)URL
{
    return [self replaceWithAsset:URL ? [[YSVLCURLAsset alloc] initWithURL:URL] : nil];
}

- (BOOL)replaceWithAsset:(YSVLCAsset *)asset
{
    return [self replaceWithPlayerItem:asset ? [[YSVLCPlayerItem alloc] initWithAsset:asset] : nil];
}

- (BOOL)replaceWithPlayerItem:(YSVLCPlayerItem *)item
{
    [self stop];
    if (!item) {
        return NO;
    }
    return YSVLCLockEXE11(self->_lock, ^YSVLCBlock {
        self->_currentItem = item;
        self->_currentItem.delegate = self;
        self->_currentItem.demuxerOptions = self->_options.demuxer;
        self->_currentItem.decoderOptions = self->_options.decoder;
        self->_currentItem.processorOptions = self->_options.processor;
        return nil;
    }, ^BOOL(YSVLCBlock block) {
        return [item open];
    });
}

- (BOOL)stop
{
    [YSVLCActivity removeTarget:self];
    return YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        YSVLCPlayerItem *currentItem = self->_currentItem;
        self->_currentItem = nil;
        self->_flags.error = nil;
        self->_flags.playing = NO;
        self->_flags.seekingIndex = 0;
        self->_flags.audioFinished = NO;
        self->_flags.videoFinished = NO;
        self->_flags.audioAvailable = NO;
        self->_flags.videoAvailable = NO;
        self->_flags.additionalAction = YSVLCInfoActionNone;
        self->_flags.lastNotificationTime = 0.0;
        self->_flags.timeInfo.cached = kCMTimeInvalid;
        self->_flags.timeInfo.playback = kCMTimeInvalid;
        self->_flags.timeInfo.duration = kCMTimeInvalid;
        self->_flags.stateInfo.player = YSVLCPlayerStateNone;
        self->_flags.stateInfo.loading = YSVLCLoadingStateNone;
        self->_flags.stateInfo.playback = YSVLCPlaybackStateNone;
        YSVLCInfoAction action = YSVLCInfoActionNone;
        YSVLCBlock b1 = [self setPlayerState:YSVLCPlayerStateNone action:&action];
        YSVLCBlock b2 = [self setPlaybackState:&action];
        YSVLCBlock b3 = [self setLoadingState:YSVLCLoadingStateNone action:&action];
        YSVLCBlock b4 = [self infoCallback:action];
        return ^{
            [currentItem close];
            [self->_clock close];
            [self->_audioRenderer close];
            [self->_videoRenderer close];
            b1(); b2(); b3(); b4();
        };
    });
}

#pragma mark - Playback

- (BOOL)play
{
    self->_wantsToPlay = YES;
    [YSVLCActivity addTarget:self];
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return self->_flags.stateInfo.player == YSVLCPlayerStateReady;
    }, ^YSVLCBlock {
        self->_flags.playing = YES;
        YSVLCInfoAction action = YSVLCInfoActionNone;
        YSVLCBlock b1 = [self setPlaybackState:&action];
        YSVLCBlock b2 = [self infoCallback:action];
        return ^{b1(); b2();};
    });
}

- (BOOL)pause
{
    self->_wantsToPlay = NO;
    [YSVLCActivity removeTarget:self];
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return self->_flags.stateInfo.player == YSVLCPlayerStateReady;
    }, ^YSVLCBlock {
        self->_flags.playing = NO;
        YSVLCInfoAction action = YSVLCInfoActionNone;
        YSVLCBlock b1 = [self setPlaybackState:&action];
        YSVLCBlock b2 = [self infoCallback:action];
        return ^{b1(); b2();};
    });
}

-  (BOOL)seekable
{
    YSVLCPlayerItem *currentItem = [self currentItem];
    return [currentItem seekable];
}

- (BOOL)seekToTime:(CMTime)time
{
    return [self seekToTime:time result:nil];
}

- (BOOL)seekToTime:(CMTime)time result:(YSVLCSeekResult)result
{
    return [self seekToTime:time toleranceBefor:kCMTimeInvalid toleranceAfter:kCMTimeInvalid result:result];
}

- (BOOL)seekToTime:(CMTime)time toleranceBefor:(CMTime)toleranceBefor toleranceAfter:(CMTime)toleranceAfter result:(YSVLCSeekResult)result
{
    __block NSUInteger seekingCount = 0;
    __block YSVLCPlayerItem *currentItem = nil;
    BOOL ret = YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return self->_flags.stateInfo.player == YSVLCPlayerStateReady;
    }, ^YSVLCBlock {
        self->_flags.seekingIndex += 1;
        currentItem = self->_currentItem;
        seekingCount = self->_flags.seekingIndex;
        YSVLCInfoAction action = YSVLCInfoActionNone;
        YSVLCBlock b1 = [self setPlaybackState:&action];
        YSVLCBlock b2 = [self infoCallback:action];
        return ^{b1(); b2();};
    });
    if (!ret) {
        return NO;
    }
    YSVLCWeakify(self)
    return [currentItem seekToTime:time toleranceBefor:toleranceBefor toleranceAfter:toleranceAfter result:^(CMTime time, NSError *error) {
        YSVLCStrongify(self)
        YSVLCLockCondEXE11(self->_lock, ^BOOL {
            return seekingCount == self->_flags.seekingIndex;
        }, ^YSVLCBlock {
            YSVLCBlock b1 = ^{};
            self->_flags.seekingIndex = 0;
            if (!error) {
                self->_flags.audioFinished = NO;
                self->_flags.videoFinished = NO;
                self->_flags.lastNotificationTime = 0.0;
                b1 = ^{
                    [self->_clock flush];
                    [self->_audioRenderer flush];
                    [self->_videoRenderer flush];
                };
            }
            YSVLCInfoAction action = YSVLCInfoActionNone;
            YSVLCBlock b2 = [self setPlaybackState:&action];
            YSVLCBlock b3 = [self infoCallback:action];
            return ^{b1(); b2(); b3();};
        }, ^BOOL(YSVLCBlock block) {
            block();
            if (result) {
                [self callback:^{
                    result(time, error);
                }];
            }
            return YES;
        });
    }];
}

#pragma mark - YSVLCClockDelegate

- (void)clock:(YSVLCClock *)clock didChcnageCurrentTime:(CMTime)currentTime
{
    YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        YSVLCInfoAction action = YSVLCInfoActionNone;
        [self setPlaybackTime:currentTime action:&action];
        return [self infoCallback:action];
    });
}

#pragma mark - YSVLCRenderableDelegate

- (void)renderable:(id<YSVLCRenderable>)renderable didChangeState:(YSVLCRenderableState)state
{
    NSAssert(state != YSVLCRenderableStateFailed, @"Invaild renderer, %@", renderable);
}

- (void)renderable:(id<YSVLCRenderable>)renderable didChangeCapacity:(YSVLCCapacity)capacity
{
    if (YSVLCCapacityIsEmpty(capacity)) {
        YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
            if (YSVLCCapacityIsEmpty(self->_audioRenderer.capacity) && [self->_currentItem isFinished:YSVLCMediaTypeAudio]) {
                self->_flags.audioFinished = YES;
            }
            if (YSVLCCapacityIsEmpty(self->_videoRenderer.capacity) && [self->_currentItem isFinished:YSVLCMediaTypeVideo]) {
                self->_flags.videoFinished = YES;
            }
            YSVLCInfoAction action = YSVLCInfoActionNone;
            YSVLCBlock b1 = [self setPlaybackState:&action];
            YSVLCBlock b2 = [self infoCallback:action];
            return ^{b1(); b2();};
        });
    }
}

- (__kindof YSVLCFrame *)renderable:(id<YSVLCRenderable>)renderable fetchFrame:(YSVLCTimeReader)timeReader
{
    YSVLCPlayerItem *currentItem = self.currentItem;
    if (renderable == self->_audioRenderer) {
        return [currentItem copyAudioFrame:timeReader];
    } else if (renderable == self->_videoRenderer) {
        return [currentItem copyVideoFrame:timeReader];
    }
    return nil;
}

#pragma mark - YSVLCPlayerItemDelegate

- (void)playerItem:(YSVLCPlayerItem *)playerItem didChangeState:(YSVLCPlayerItemState)state
{
    YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        YSVLCInfoAction action = YSVLCInfoActionNone;
        YSVLCBlock b1 = ^{}, b2 = ^{}, b3 = ^{}, b4 = ^{};
        switch (state) {
            case YSVLCPlayerItemStateOpening: {
                b1 = [self setPlayerState:YSVLCPlayerStatePreparing action:&action];
            }
                break;
            case YSVLCPlayerItemStateOpened: {
                CMTime duration = self->_currentItem.duration;
                [self setDuration:duration action:&action];
                [self setPlaybackTime:kCMTimeZero action:&action];
                [self setCachedDuration:kCMTimeZero action:&action];
                b1 = ^{
                    [self->_clock open];
                    if ([playerItem isAvailable:YSVLCMediaTypeAudio]) {
                        self->_flags.audioAvailable = YES;
                        [self->_audioRenderer open];
                    }
                    if ([playerItem isAvailable:YSVLCMediaTypeVideo]) {
                        self->_flags.videoAvailable = YES;
                        [self->_videoRenderer open];
                    }
                };
                b2 = [self setPlayerState:YSVLCPlayerStateReady action:&action];
                b3 = [self setLoadingState:YSVLCLoadingStateStalled action:&action];
                b4 = ^{
                    [playerItem start];
                };
            }
                break;
            case YSVLCPlayerItemStateReading: {
                b1 = [self setPlaybackState:&action];
            }
                break;
            case YSVLCPlayerItemStateFinished: {
                b1 = [self setLoadingState:YSVLCLoadingStateFinished action:&action];
                if (YSVLCCapacityIsEmpty(self->_audioRenderer.capacity)) {
                    self->_flags.audioFinished = YES;
                }
                if (YSVLCCapacityIsEmpty(self->_videoRenderer.capacity)) {
                    self->_flags.videoFinished = YES;
                }
                b2 = [self setPlaybackState:&action];
            }
                break;
            case YSVLCPlayerItemStateFailed: {
                self->_flags.error = [playerItem.error copy];
                b1 = [self setPlayerState:YSVLCPlayerStateFailed action:&action];
            }
                break;
            default:
                break;
        }
        YSVLCBlock b5 = [self infoCallback:action];
        return ^{b1(); b2(); b3(); b4(); b5();};
    });
}

- (void)playerItem:(YSVLCPlayerItem *)playerItem didChangeCapacity:(YSVLCCapacity)capacity type:(YSVLCMediaType)type
{
    BOOL should = NO;
    if (type == YSVLCMediaTypeAudio &&
        ![playerItem isFinished:YSVLCMediaTypeAudio]) {
        should = YES;
    } else if (type == YSVLCMediaTypeVideo &&
               ![playerItem isFinished:YSVLCMediaTypeVideo] &&
               (![playerItem isAvailable:YSVLCMediaTypeAudio] || [playerItem isFinished:YSVLCMediaTypeAudio])) {
        should = YES;
    }
    if (should) {
        YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
            YSVLCInfoAction action = YSVLCInfoActionNone;
            CMTime duration = capacity.duration;
            YSVLCLoadingState loadingState = (YSVLCCapacityIsEmpty(capacity) || self->_flags.stateInfo.loading == YSVLCLoadingStateFinished) ? YSVLCLoadingStateStalled : YSVLCLoadingStatePlaybale;
            [self setCachedDuration:duration action:&action];
            YSVLCBlock b1 = [self setLoadingState:loadingState action:&action];
            YSVLCBlock b2 = [self infoCallback:action];
            return ^{b1(); b2();};
        });
    }
}

#pragma mark - Notification

- (YSVLCBlock)infoCallback:(YSVLCInfoAction)action
{
    action &= ~self->_actionMask;
    BOOL needed = NO;
    if (action & YSVLCInfoActionState) {
        needed = YES;
    } else if (action & YSVLCInfoActionTime) {
        NSTimeInterval currentTime = CACurrentMediaTime();
        NSTimeInterval interval = currentTime - self->_flags.lastNotificationTime;
        if (self->_flags.playing == NO ||
            interval >= self->_minimumTimeInfoInterval) {
            needed = YES;
            self->_flags.lastNotificationTime = currentTime;
        } else {
            self->_flags.additionalAction |= (action & YSVLCInfoActionTime);
        }
    }
    if (!needed) {
        return ^{};
    }
    action |= self->_flags.additionalAction;
    self->_flags.additionalAction = YSVLCInfoActionNone;
    NSValue *timeInfo = [NSValue value:&self->_flags.timeInfo withObjCType:@encode(YSVLCTimeInfo)];
    NSValue *stateInfo = [NSValue value:&self->_flags.stateInfo withObjCType:@encode(YSVLCStateInfo)];
    id userInfo = @{YSVLCPlayerTimeInfoUserInfoKey : timeInfo,
                    YSVLCPlayerStateInfoUserInfoKey : stateInfo,
                    YSVLCPlayerInfoActionUserInfoKey : @(action)};
    return ^{
        [self callback:^{
            [[NSNotificationCenter defaultCenter] postNotificationName:YSVLCPlayerDidChangeInfosNotification
                                                                object:self
                                                              userInfo:userInfo];
        }];
    };
}

- (void)callback:(void (^)(void))block
{
    if (!block) {
        return;
    }
    if (self->_notificationQueue) {
        [self->_notificationQueue addOperation:[NSBlockOperation blockOperationWithBlock:block]];
    } else {
        block();
    }
}

+ (YSVLCTimeInfo)timeInfoFromUserInfo:(NSDictionary *)userInfo
{
    YSVLCTimeInfo info;
    NSValue *value = userInfo[YSVLCPlayerTimeInfoUserInfoKey];
    [value getValue:&info];
    return info;
}

+ (YSVLCStateInfo)stateInfoFromUserInfo:(NSDictionary *)userInfo
{
    YSVLCStateInfo info;
    NSValue *value = userInfo[YSVLCPlayerStateInfoUserInfoKey];
    [value getValue:&info];
    return info;
}

+ (YSVLCInfoAction)infoActionFromUserInfo:(NSDictionary *)userInfo
{
    return [userInfo[YSVLCPlayerInfoActionUserInfoKey] unsignedIntegerValue];
}

#if YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV
- (void)interruptionHandler:(NSNotification *)notification
{
    if (self->_pausesWhenInterrupted == YES) {
        AVAudioSessionInterruptionType type = [notification.userInfo[AVAudioSessionInterruptionTypeKey] unsignedIntegerValue];
        if (type == AVAudioSessionInterruptionTypeBegan) {
            [self pause];
        }
    }
}

- (void)enterBackgroundHandler:(NSNotification *)notification
{
    if (self->_pausesWhenEnteredBackground) {
        [self pause];
    } else if (self->_pausesWhenEnteredBackgroundIfNoAudioTrack) {
        YSVLCLockCondEXE11(self->_lock, ^BOOL {
            return self->_flags.audioAvailable == NO && self->_flags.videoAvailable == YES;
        }, nil, ^BOOL(YSVLCBlock block) {
            return [self pause];
        });
    }
}
#endif

- (void)resetVRSensor
{
    [self->_videoRenderer resetVRSensor];
}

@end
