//
//  YSVLCPlayerItem.m
//  YSVLCPlayer
//
//  Created by Single on 2018/1/16.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCPlayerItem.h"
#import "YSVLCPlayerItem+Internal.h"
#import "YSVLCAudioProcessor.h"
#import "YSVLCVideoProcessor.h"
#import "YSVLCObjectQueue.h"
#import "YSVLCFrameOutput.h"
#import "YSVLCMacro.h"
#import "YSVLCLock.h"

@interface YSVLCPlayerItem () <YSVLCFrameOutputDelegate>

{
    struct {
        NSError *error;
        YSVLCPlayerItemState state;
        BOOL audioFinished;
        BOOL videoFinished;
    } _flags;
    BOOL _capacityFlags[8];
    YSVLCCapacity _capacities[8];
}

@property (nonatomic, strong, readonly) NSLock *lock;
@property (nonatomic, strong, readonly) YSVLCObjectQueue *audioQueue;
@property (nonatomic, strong, readonly) YSVLCObjectQueue *videoQueue;
@property (nonatomic, strong, readonly) YSVLCFrameOutput *frameOutput;
@property (nonatomic, strong, readonly) YSVLCAudioProcessor *audioProcessor;
@property (nonatomic, strong, readonly) YSVLCVideoProcessor *videoProcessor;

@end

@implementation YSVLCPlayerItem

- (instancetype)initWithAsset:(YSVLCAsset *)asset
{
    if (self = [super init]) {
        self->_lock = [[NSLock alloc] init];
        self->_frameOutput = [[YSVLCFrameOutput alloc] initWithAsset:asset];
        self->_frameOutput.delegate = self;
        self->_audioQueue = [[YSVLCObjectQueue alloc] init];
        self->_videoQueue = [[YSVLCObjectQueue alloc] init];
        for (int i = 0; i < 8; i++) {
            self->_capacityFlags[i] = NO;
            self->_capacities[i] = YSVLCCapacityCreate();
        }
    }
    return self;
}

- (void)dealloc
{
    YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return self->_flags.state != YSVLCPlayerItemStateClosed;
    }, ^YSVLCBlock {
        [self setState:YSVLCPlayerItemStateClosed];
        [self->_frameOutput close];
        YSVLCLockEXE00(self->_lock, ^{
            [self->_audioProcessor close];
            [self->_videoProcessor close];
            [self->_audioQueue destroy];
            [self->_videoQueue destroy];
        });
        return nil;
    });
}

#pragma mark - Mapping

YSVLCGet0Map(CMTime, duration, self->_frameOutput)
YSVLCGet0Map(NSDictionary *, metadata, self->_frameOutput)
YSVLCGet0Map(NSArray<YSVLCTrack *> *, tracks, self->_frameOutput)
YSVLCGet0Map(YSVLCDemuxerOptions *, demuxerOptions, self->_frameOutput)
YSVLCGet0Map(YSVLCDecoderOptions *, decoderOptions, self->_frameOutput)
YSVLCSet1Map(void, setDemuxerOptions, YSVLCDemuxerOptions *, self->_frameOutput)
YSVLCSet1Map(void, setDecoderOptions, YSVLCDecoderOptions *, self->_frameOutput)

#pragma mark - Setter & Getter

- (YSVLCBlock)setState:(YSVLCPlayerItemState)state
{
    if (self->_flags.state == state) {
        return ^{};
    }
    self->_flags.state = state;
    return ^{
        [self->_delegate playerItem:self didChangeState:state];
    };
}

- (YSVLCPlayerItemState)state
{
    __block YSVLCPlayerItemState ret = YSVLCPlayerItemStateNone;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_flags.state;
    });
    return ret;
}

- (NSError *)error
{
    __block NSError *ret = nil;
    YSVLCLockEXE00(self->_lock, ^{
        ret = [self->_flags.error copy];
    });
    return ret;
}

- (YSVLCCapacity)capacityWithType:(YSVLCMediaType)type
{
    __block YSVLCCapacity ret;
    YSVLCLockEXE00(self->_lock, ^{
         ret = self->_capacities[type];
    });
    return ret;
}

- (BOOL)isAvailable:(YSVLCMediaType)type
{
    __block BOOL ret = NO;
    YSVLCLockEXE00(self->_lock, ^{
        if (type == YSVLCMediaTypeAudio) {
            ret = self->_audioSelection.tracks.count > 0;
        } else if (type == YSVLCMediaTypeVideo) {
            ret = self->_videoSelection.tracks.count > 0;
        }
    });
    return ret;
}

- (BOOL)isFinished:(YSVLCMediaType)type
{
    __block BOOL ret = NO;
    YSVLCLockEXE00(self->_lock, ^{
        if (type == YSVLCMediaTypeAudio) {
            ret = self->_flags.audioFinished;
        } else if (type == YSVLCMediaTypeVideo) {
            ret = self->_flags.videoFinished;
        }
    });
    return ret;
}

- (void)setAudioSelection:(YSVLCTrackSelection *)audioSelection action:(YSVLCTrackSelectionAction)action
{
    YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        self->_audioSelection = [audioSelection copy];
        if (action & YSVLCTrackSelectionActionTracks) {
            NSMutableArray *m = [NSMutableArray array];
            [m addObjectsFromArray:self->_audioSelection.tracks];
            [m addObjectsFromArray:self->_videoSelection.tracks];
            [self->_frameOutput selectTracks:[m copy]];
        }
        if (action > 0) {
            [self->_audioProcessor setSelection:self->_audioSelection action:action];
        }
        return nil;
    });
}

- (void)setVideoSelection:(YSVLCTrackSelection *)videoSelection action:(YSVLCTrackSelectionAction)action
{
    YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        self->_videoSelection = [videoSelection copy];
        if (action & YSVLCTrackSelectionActionTracks) {
            NSMutableArray *m = [NSMutableArray array];
            [m addObjectsFromArray:self->_audioSelection.tracks];
            [m addObjectsFromArray:self->_videoSelection.tracks];
            [self->_frameOutput selectTracks:[m copy]];
        }
        if (action > 0) {
            [self->_videoProcessor setSelection:self->_videoSelection action:action];
        }
        return nil;
    });
}

#pragma mark - Control

- (BOOL)open
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCPlayerItemStateNone;
    }, ^YSVLCBlock {
        return [self setState:YSVLCPlayerItemStateOpening];
    }, ^BOOL(YSVLCBlock block) {
        block();
        return [self->_frameOutput open];
    });
}

- (BOOL)start
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCPlayerItemStateOpened;
    }, ^YSVLCBlock {
        return [self setState:YSVLCPlayerItemStateReading];;
    }, ^BOOL(YSVLCBlock block) {
        block();
        return [self->_frameOutput start];
    });
}

- (BOOL)close
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state != YSVLCPlayerItemStateClosed;
    }, ^YSVLCBlock {
        return [self setState:YSVLCPlayerItemStateClosed];
    }, ^BOOL(YSVLCBlock block) {
        block();
        [self->_frameOutput close];
        YSVLCLockEXE00(self->_lock, ^{
            [self->_audioProcessor close];
            [self->_videoProcessor close];
            [self->_audioQueue destroy];
            [self->_videoQueue destroy];
        });
        return YES;
    });
}

- (BOOL)seekable
{
    return self->_frameOutput.seekable;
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
    YSVLCWeakify(self)
    return ![self->_frameOutput seekToTime:time toleranceBefor:toleranceBefor toleranceAfter:toleranceAfter result:^(CMTime time, NSError *error) {
        YSVLCStrongify(self)
        if (!error) {
            YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
                [self->_audioProcessor flush];
                [self->_videoProcessor flush];
                [self->_audioQueue flush];
                [self->_videoQueue flush];
                YSVLCBlock b1 = [self setFrameQueueCapacity:YSVLCMediaTypeAudio];
                YSVLCBlock b2 = [self setFrameQueueCapacity:YSVLCMediaTypeVideo];
                return ^{b1(); b2();};
            });
        }
        if (result) {
            result(time, error);
        }
    }];
}

- (YSVLCFrame *)copyAudioFrame:(YSVLCTimeReader)timeReader
{
    __block YSVLCFrame *ret = nil;
    YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        uint64_t discarded = 0;
        BOOL success = [self->_audioQueue getObjectAsync:&ret timeReader:timeReader discarded:&discarded];
        if (success || discarded) {
            return [self setFrameQueueCapacity:YSVLCMediaTypeAudio];
        };
        return nil;
    });
    return ret;
}

- (YSVLCFrame *)copyVideoFrame:(YSVLCTimeReader)timeReader
{
    __block YSVLCFrame *ret = nil;
    YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        uint64_t discarded = 0;
        BOOL success = [self->_videoQueue getObjectAsync:&ret timeReader:timeReader discarded:&discarded];
        if (success || discarded) {
            return [self setFrameQueueCapacity:YSVLCMediaTypeVideo];
        };
        return nil;
    });
    return ret;
}

#pragma mark - YSVLCFrameOutputDelegate

- (void)frameOutput:(YSVLCFrameOutput *)frameOutput didChangeState:(YSVLCFrameOutputState)state
{
    switch (state) {
        case YSVLCFrameOutputStateOpened: {
            YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
                NSMutableArray *video = [NSMutableArray array];
                NSMutableArray *audio = [NSMutableArray array];
                for (YSVLCTrack *obj in frameOutput.selectedTracks) {
                    if (obj.type == YSVLCMediaTypeAudio) {
                        [audio addObject:obj];
                    } else if (obj.type == YSVLCMediaTypeVideo) {
                        [video addObject:obj];
                    }
                }
                if (audio.count > 0) {
                    YSVLCTrackSelectionAction action = 0;
                    action |= YSVLCTrackSelectionActionTracks;
                    action |= YSVLCTrackSelectionActionWeights;
                    self->_audioSelection = [[YSVLCTrackSelection alloc] init];
                    self->_audioSelection.tracks = audio;
                    NSMutableArray<NSNumber *> *weights = [NSMutableArray array];
                    for (int i = 0; i < audio.count; i++) {
                        if (i == 0) {
                            [weights addObject:@(1.0)];
                        } else {
                            [weights addObject:@(0)];
                        }
                    }
                    self->_audioSelection.weights = weights;
                    self->_audioProcessor = [[self->_processorOptions.audioClass alloc] init];
                    [self->_audioProcessor setSelection:self->_audioSelection action:action];
                }
                if (video.count > 0) {
                    YSVLCTrackSelectionAction action = 0;
                    action |= YSVLCTrackSelectionActionTracks;
                    action |= YSVLCTrackSelectionActionWeights;
                    self->_videoSelection = [[YSVLCTrackSelection alloc] init];
                    self->_videoSelection.tracks = @[video.firstObject];
                    self->_videoSelection.weights = @[@(1.0)];
                    self->_videoProcessor = [[self->_processorOptions.videoClass alloc] init];
                    [self->_videoProcessor setSelection:self->_videoSelection action:action];
                }
                return [self setState:YSVLCPlayerItemStateOpened];
            });
        }
            break;
        case YSVLCFrameOutputStateReading: {
            YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
                return [self setState:YSVLCPlayerItemStateReading];
            });
        }
            break;
        case YSVLCFrameOutputStateSeeking: {
            YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
                return [self setState:YSVLCPlayerItemStateSeeking];
            });
        }
            break;
        case YSVLCFrameOutputStateFinished: {
            YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
                YSVLCFrame *aobj = [self->_audioProcessor finish];
                if (aobj) {
                    [self->_audioQueue putObjectSync:aobj];
                    [aobj unlock];
                }
                YSVLCFrame *vobj = [self->_videoProcessor finish];
                if (vobj) {
                    [self->_videoQueue putObjectSync:vobj];
                    [vobj unlock];
                }
                YSVLCBlock b1 = [self setFrameQueueCapacity:YSVLCMediaTypeAudio];
                YSVLCBlock b2 = [self setFrameQueueCapacity:YSVLCMediaTypeVideo];
                YSVLCBlock b3 = [self setFinishedIfNeeded];
                return ^{b1(); b2(); b3();};
            });
        }
            break;
        case YSVLCFrameOutputStateFailed: {
            YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
                self->_flags.error = [frameOutput.error copy];
                return [self setState:YSVLCPlayerItemStateFailed];
            });
        }
            break;
        default:
            break;
    }
}

- (void)frameOutput:(YSVLCFrameOutput *)frameOutput didChangeCapacity:(YSVLCCapacity)capacity type:(YSVLCMediaType)type
{
    YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        YSVLCCapacity additional = [self frameQueueCapacity:type];
        return [self setCapacity:YSVLCCapacityAdd(capacity, additional) type:type];
    });
}

- (void)frameOutput:(YSVLCFrameOutput *)frameOutput didOutputFrames:(NSArray<__kindof YSVLCFrame *> *)frames needsDrop:(BOOL (^)(void))needsDrop
{
    YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        if (needsDrop && needsDrop()) {
            return nil;
        }
        BOOL hasAudio = NO, hasVideo = NO;
        NSArray<__kindof YSVLCFrame *> *objs = frames;
        for (NSInteger i = 0; i < objs.count; i++) {
            __kindof YSVLCFrame *obj = objs[i];
            [obj lock];
            YSVLCMediaType type = obj.track.type;
            if (type == YSVLCMediaTypeAudio) {
                obj = [self->_audioProcessor putFrame:obj];
                if (obj) {
                    hasAudio = YES;
                    [self->_audioQueue putObjectSync:obj];
                }
            } else if (type == YSVLCMediaTypeVideo) {
                obj = [self->_videoProcessor putFrame:obj];
                if (obj) {
                    hasVideo = YES;
                    [self->_videoQueue putObjectSync:obj];
                }
            }
            [obj unlock];
        }
        YSVLCBlock b1 = ^{}, b2 = ^{};
        if (hasAudio) {
            b1 = [self setFrameQueueCapacity:YSVLCMediaTypeAudio];
        }
        if (hasVideo) {
            b2 = [self setFrameQueueCapacity:YSVLCMediaTypeVideo];
        }
        return ^{b1(); b2();};
    });
}

#pragma mark - Capacity

- (YSVLCBlock)setFrameQueueCapacity:(YSVLCMediaType)type
{
    BOOL paused = NO;
    if (type == YSVLCMediaTypeAudio) {
        paused = _audioQueue.capacity.count > 5;
    } else if (type == YSVLCMediaTypeVideo) {
        paused = _videoQueue.capacity.count > 3;
    }
    YSVLCBlock b1 = ^{
        if (paused) {
            [self->_frameOutput pause:type];
        } else {
            [self->_frameOutput resume:type];
        }
    };
    YSVLCCapacity capacity = [self frameQueueCapacity:type];
    YSVLCCapacity additional = [self->_frameOutput capacityWithType:type];
    YSVLCBlock b2 = [self setCapacity:YSVLCCapacityAdd(capacity, additional) type:type];
    return ^{b1(); b2();};
}

- (YSVLCCapacity)frameQueueCapacity:(YSVLCMediaType)type
{
    YSVLCCapacity capacity = YSVLCCapacityCreate();
    if (type == YSVLCMediaTypeAudio) {
        capacity = self->_audioQueue.capacity;
        if (self->_audioProcessor) {
            capacity = YSVLCCapacityAdd(capacity, self->_audioProcessor.capacity);
        }
    } else if (type == YSVLCMediaTypeVideo) {
        capacity = self->_videoQueue.capacity;
        if (self->_videoProcessor) {
            capacity = YSVLCCapacityAdd(capacity, self->_videoProcessor.capacity);
        }
    }
    return capacity;
}

- (YSVLCBlock)setCapacity:(YSVLCCapacity)capacity type:(YSVLCMediaType)type
{
    YSVLCCapacity obj = self->_capacities[type];
    if (YSVLCCapacityIsEqual(obj, capacity)) {
        return ^{};
    }
    self->_capacityFlags[type] = YES;
    self->_capacities[type] = capacity;
    YSVLCBlock b1 = ^{
        [self->_delegate playerItem:self didChangeCapacity:capacity type:type];
    };
    YSVLCBlock b2 = [self setFinishedIfNeeded];
    return ^{b1(); b2();};
}

- (YSVLCBlock)setFinishedIfNeeded
{
    BOOL nomore = self->_frameOutput.state == YSVLCFrameOutputStateFinished;
    YSVLCCapacity ac = self->_capacities[YSVLCMediaTypeAudio];
    YSVLCCapacity vc = self->_capacities[YSVLCMediaTypeVideo];
    self->_flags.audioFinished = nomore && (!self->_capacityFlags[YSVLCMediaTypeAudio] || YSVLCCapacityIsEmpty(ac));
    self->_flags.videoFinished = nomore && (!self->_capacityFlags[YSVLCMediaTypeVideo] || YSVLCCapacityIsEmpty(vc));
    if (self->_flags.audioFinished && self->_flags.videoFinished) {
        return [self setState:YSVLCPlayerItemStateFinished];
    }
    return ^{};
}

@end
