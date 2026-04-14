//
//  YSVLCAudioRenderer.m
//  YSVLCPlayer
//
//  Created by Single on 2018/1/19.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCAudioRenderer.h"
#import "YSVLCRenderer+Internal.h"
#import "YSVLCAudioPlayer.h"
#import "YSVLCAudioFrame.h"
#import "YSVLCOptions.h"
#import "YSVLCFFmpeg.h"
#import "YSVLCLock.h"

@interface YSVLCAudioRenderer () <YSVLCAudioPlayerDelegate>

{
    struct {
        YSVLCRenderableState state;
        CMTime renderTime;
        CMTime renderDuration;
        int bufferCopiedFrames;
        int currentFrameCopiedFrames;
    } _flags;
    YSVLCCapacity _capacity;
}

@property (nonatomic, strong, readonly) NSLock *lock;
@property (nonatomic, strong, readonly) YSVLCClock *clock;
@property (nonatomic, strong, readonly) YSVLCAudioPlayer *player;
@property (nonatomic, strong, readonly) YSVLCAudioFrame *currentFrame;

@end

@implementation YSVLCAudioRenderer

@synthesize rate = _rate;
@synthesize pitch = _pitch;
@synthesize volume = _volume;
@synthesize delegate = _delegate;
@synthesize descriptor = _descriptor;

+ (YSVLCAudioDescriptor *)supportedAudioDescriptor
{
    return [[YSVLCAudioDescriptor alloc] init];
}

- (instancetype)init
{
    NSAssert(NO, @"Invalid Function.");
    return nil;
}

- (instancetype)initWithClock:(YSVLCClock *)clock
{
    if (self = [super init]) {
        self->_clock = clock;
        self->_rate = 1.0;
        self->_pitch = 0.0;
        self->_volume = 1.0;
        self->_lock = [[NSLock alloc] init];
        self->_capacity = YSVLCCapacityCreate();
        self->_descriptor = [YSVLCAudioRenderer supportedAudioDescriptor];
    }
    return self;
}

- (void)dealloc
{
    [self close];
}

#pragma mark - Setter & Getter

- (YSVLCBlock)setState:(YSVLCRenderableState)state
{
    if (self->_flags.state == state) {
        return ^{};
    }
    self->_flags.state = state;
    return ^{
        [self.delegate renderable:self didChangeState:state];
    };
}

- (YSVLCRenderableState)state
{
    __block YSVLCRenderableState ret = YSVLCRenderableStateNone;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_flags.state;
    });
    return ret;
}

- (YSVLCCapacity)capacity
{
    __block YSVLCCapacity ret;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_capacity;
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
        self->_player.rate = rate;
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

- (void)setPitch:(Float64)pitch
{
    YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_pitch != pitch;
    }, ^YSVLCBlock {
        self->_pitch = pitch;
        return nil;
    }, ^BOOL(YSVLCBlock block) {
        self->_player.pitch = pitch;
        return YES;
    });
}

- (Float64)pitch
{
    __block Float64 ret = 0.0f;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_pitch;
    });
    return ret;
}

- (void)setVolume:(Float64)volume
{
    YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_volume != volume;
    }, ^YSVLCBlock {
        self->_volume = volume;
        return nil;
    }, ^BOOL(YSVLCBlock block) {
        self->_player.volume = volume;
        return YES;
    });
}

- (Float64)volume
{
    __block Float64 ret = 1.0f;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_volume;
    });
    return ret;
}

- (YSVLCAudioDescriptor *)descriptor
{
    __block YSVLCAudioDescriptor *ret = nil;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_descriptor;
    });
    return ret;
}

#pragma mark - Interface

- (BOOL)open
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCRenderableStateNone;
    }, ^YSVLCBlock {
        self->_player = [[YSVLCAudioPlayer alloc] init];
        self->_player.delegate = self;
        self->_player.rate = self->_rate;
        self->_player.pitch = self->_pitch;
        self->_player.volume = self->_volume;
        return [self setState:YSVLCRenderableStatePaused];
    }, nil);
}

- (BOOL)close
{
    return YSVLCLockEXE11(self->_lock, ^YSVLCBlock {
        self->_flags.currentFrameCopiedFrames = 0;
        self->_flags.bufferCopiedFrames = 0;
        self->_flags.renderTime = kCMTimeZero;
        self->_flags.renderDuration = kCMTimeZero;
        self->_capacity = YSVLCCapacityCreate();
        [self->_currentFrame unlock];
        self->_currentFrame = nil;
        return [self setState:YSVLCRenderableStateNone];
    }, ^BOOL(YSVLCBlock block) {
        [self->_player pause];
        self->_player = nil;
        block();
        return YES;
    });
}

- (BOOL)pause
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCRenderableStateRendering || self->_flags.state == YSVLCRenderableStateFinished;
    }, ^YSVLCBlock {
        return [self setState:YSVLCRenderableStatePaused];
    }, ^BOOL(YSVLCBlock block) {
        [self->_player pause];
        block();
        return YES;
    });
}

- (BOOL)resume
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCRenderableStatePaused || self->_flags.state == YSVLCRenderableStateFinished;
    }, ^YSVLCBlock {
        return [self setState:YSVLCRenderableStateRendering];
    }, ^BOOL(YSVLCBlock block) {
        [self->_player play];
        block();
        return YES;
    });
}

- (BOOL)flush
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCRenderableStatePaused || self->_flags.state == YSVLCRenderableStateRendering || self->_flags.state == YSVLCRenderableStateFinished;
    }, ^YSVLCBlock {
        [self->_currentFrame unlock];
        self->_currentFrame = nil;
        self->_flags.currentFrameCopiedFrames = 0;
        self->_flags.bufferCopiedFrames = 0;
        self->_flags.renderTime = kCMTimeZero;
        self->_flags.renderDuration = kCMTimeZero;
        return ^{};
    }, ^BOOL(YSVLCBlock block) {
        [self->_player flush];
        block();
        return YES;
    });
}

- (BOOL)finish
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCRenderableStateRendering || self->_flags.state == YSVLCRenderableStatePaused;
    }, ^YSVLCBlock {
        return [self setState:YSVLCRenderableStateFinished];
    }, ^BOOL(YSVLCBlock block) {
        [self->_player pause];
        block();
        return YES;
    });
}


#pragma mark - YSVLCAudioPlayerDelegate

- (void)audioPlayer:(YSVLCAudioPlayer *)player render:(const AudioTimeStamp *)timeStamp data:(AudioBufferList *)data numberOfFrames:(UInt32)numberOfFrames
{
    [self->_lock lock];
    self->_flags.bufferCopiedFrames = 0;
    self->_flags.renderTime = kCMTimeZero;
    self->_flags.renderDuration = kCMTimeZero;
    if (self->_flags.state != YSVLCRenderableStateRendering) {
        [self->_lock unlock];
        return;
    }
    UInt32 bufferLeftFrames = numberOfFrames;
    while (YES) {
        if (bufferLeftFrames <= 0) {
            [self->_lock unlock];
            break;
        }
        if (!self->_currentFrame) {
            [self->_lock unlock];
            YSVLCAudioFrame *frame = [self.delegate renderable:self fetchFrame:nil];
            if (!frame) {
                break;
            }
            [self->_lock lock];
            self->_currentFrame = frame;
        }
        YSVLCAudioDescriptor *descriptor = self->_currentFrame.descriptor;
        NSAssert(descriptor.format == AV_SAMPLE_FMT_FLTP, @"Invaild audio frame format.");
        UInt32 currentFrameLeftFrames = self->_currentFrame.numberOfSamples - self->_flags.currentFrameCopiedFrames;
        UInt32 framesToCopy = MIN(bufferLeftFrames, currentFrameLeftFrames);
        UInt32 sizeToCopy = framesToCopy * (UInt32)sizeof(float);
        UInt32 bufferOffset = self->_flags.bufferCopiedFrames * (UInt32)sizeof(float);
        UInt32 currentFrameOffset = self->_flags.currentFrameCopiedFrames * (UInt32)sizeof(float);
        for (int i = 0; i < data->mNumberBuffers && i < descriptor.numberOfChannels; i++) {
            memcpy(data->mBuffers[i].mData + bufferOffset, self->_currentFrame.data[i] + currentFrameOffset, sizeToCopy);
        }
        if (self->_flags.bufferCopiedFrames == 0) {
            CMTime duration = CMTimeMultiplyByRatio(self->_currentFrame.duration, self->_flags.currentFrameCopiedFrames, self->_currentFrame.numberOfSamples);
            self->_flags.renderTime = CMTimeAdd(self->_currentFrame.timeStamp, duration);
        }
        CMTime duration = CMTimeMultiplyByRatio(self->_currentFrame.duration, framesToCopy, self->_currentFrame.numberOfSamples);
        self->_flags.renderDuration = CMTimeAdd(self->_flags.renderDuration, duration);
        self->_flags.bufferCopiedFrames += framesToCopy;
        self->_flags.currentFrameCopiedFrames += framesToCopy;
        if (self->_currentFrame.numberOfSamples <= self->_flags.currentFrameCopiedFrames) {
            [self->_currentFrame unlock];
            self->_currentFrame = nil;
            self->_flags.currentFrameCopiedFrames = 0;
        }
        bufferLeftFrames -= framesToCopy;
    }
    UInt32 framesCopied = numberOfFrames - bufferLeftFrames;
    UInt32 sizeCopied = framesCopied * (UInt32)sizeof(float);
    for (int i = 0; i < data->mNumberBuffers; i++) {
        UInt32 sizeLeft = data->mBuffers[i].mDataByteSize - sizeCopied;
        if (sizeLeft > 0) {
            memset(data->mBuffers[i].mData + sizeCopied, 0, sizeLeft);
        }
    }
}

- (void)audioPlayer:(YSVLCAudioPlayer *)player didRender:(const AudioTimeStamp *)timestamp
{
    [self->_lock lock];
    CMTime renderTime = self->_flags.renderTime;
    CMTime renderDuration = CMTimeMultiplyByFloat64(self->_flags.renderDuration, self->_rate);
    CMTime frameDuration = !self->_currentFrame ? kCMTimeZero : CMTimeMultiplyByRatio(self->_currentFrame.duration, self->_currentFrame.numberOfSamples - self->_flags.currentFrameCopiedFrames, self->_currentFrame.numberOfSamples);
    YSVLCBlock clockBlock = ^{};
    if (self->_flags.state == YSVLCRenderableStateRendering) {
        if (self->_flags.bufferCopiedFrames) {
            clockBlock = ^{
                [self->_clock setAudioTime:renderTime running:YES];
            };
        } else {
            clockBlock = ^{
                [self->_clock setAudioTime:kCMTimeInvalid running:NO];
            };
        }
    }
    YSVLCCapacity capacity = YSVLCCapacityCreate();
    capacity.duration = CMTimeAdd(renderDuration, frameDuration);
    YSVLCBlock capacityBlock = ^{};
    if (!YSVLCCapacityIsEqual(self->_capacity, capacity)) {
        self->_capacity = capacity;
        capacityBlock = ^{
            [self.delegate renderable:self didChangeCapacity:capacity];
        };
    }
    [self->_lock unlock];
    clockBlock();
    capacityBlock();
}

@end
