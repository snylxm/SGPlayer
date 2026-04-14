//
//  YSVLCFrameOutput.m
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/22.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCFrameOutput.h"
#import "YSVLCAudioDecoder.h"
#import "YSVLCVideoDecoder.h"
#import "YSVLCPacketOutput.h"
#import "YSVLCDecodeLoop.h"
#import "YSVLCOptions.h"
#import "YSVLCMacro.h"
#import "YSVLCLock.h"

@interface YSVLCFrameOutput () <YSVLCPacketOutputDelegate, YSVLCDecodeLoopDelegate>

{
    struct {
        NSError *error;
        YSVLCFrameOutputState state;
    } _flags;
    BOOL _capacityFlags[8];
    YSVLCCapacity _capacities[8];
}

@property (nonatomic, strong, readonly) NSLock *lock;
@property (nonatomic, strong, readonly) YSVLCDecodeLoop *audioDecoder;
@property (nonatomic, strong, readonly) YSVLCDecodeLoop *videoDecoder;
@property (nonatomic, strong, readonly) YSVLCPacketOutput *packetOutput;
@property (nonatomic, strong, readonly) NSArray<YSVLCTrack *> *finishedTracks;

@end

@implementation YSVLCFrameOutput

@synthesize selectedTracks = _selectedTracks;
@synthesize finishedTracks = _finishedTracks;

- (instancetype)initWithAsset:(YSVLCAsset *)asset
{
    if (self = [super init]) {
        self->_lock = [[NSLock alloc] init];
        self->_audioDecoder = [[YSVLCDecodeLoop alloc] initWithDecoderClass:[YSVLCAudioDecoder class]];
        self->_audioDecoder.delegate = self;
        self->_videoDecoder = [[YSVLCDecodeLoop alloc] initWithDecoderClass:[YSVLCVideoDecoder class]];
        self->_videoDecoder.delegate = self;
        self->_packetOutput = [[YSVLCPacketOutput alloc] initWithAsset:asset];
        self->_packetOutput.delegate = self;
        for (int i = 0; i < 8; i++) {
            self->_capacityFlags[i] = NO;
            self->_capacities[i] = YSVLCCapacityCreate();
        }
        [self setDecoderOptions:[YSVLCOptions sharedOptions].decoder.copy];
    }
    return self;
}

- (void)dealloc
{
    YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return self->_flags.state != YSVLCFrameOutputStateClosed;
    }, ^YSVLCBlock {
        [self setState:YSVLCFrameOutputStateClosed];
        [self->_packetOutput close];
        [self->_audioDecoder close];
        [self->_videoDecoder close];
        return nil;
    });
}

#pragma mark - Mapping

YSVLCGet0Map(CMTime, duration, self->_packetOutput)
YSVLCGet0Map(NSDictionary *, metadata, self->_packetOutput)
YSVLCGet0Map(NSArray<YSVLCTrack *> *, tracks, self->_packetOutput)
YSVLCGet00Map(YSVLCDemuxerOptions *,demuxerOptions, options, self->_packetOutput)
YSVLCGet00Map(YSVLCDecoderOptions *, decoderOptions, options, self->_audioDecoder)
YSVLCSet11Map(void, setDemuxerOptions, setOptions, YSVLCDemuxerOptions *, self->_packetOutput)

#pragma mark - Setter & Getter

- (void)setDecoderOptions:(YSVLCDecoderOptions *)decoderOptions
{
    self->_audioDecoder.options = decoderOptions;
    self->_videoDecoder.options = decoderOptions;
}

- (YSVLCBlock)setState:(YSVLCFrameOutputState)state
{
    if (self->_flags.state == state) {
        return ^{};
    }
    self->_flags.state = state;
    return ^{
        [self->_delegate frameOutput:self didChangeState:state];
    };
}

- (YSVLCFrameOutputState)state
{
    __block YSVLCFrameOutputState ret = YSVLCFrameOutputStateNone;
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

- (BOOL)selectTracks:(NSArray<YSVLCTrack *> *)tracks
{
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return ![self->_selectedTracks isEqualToArray:tracks];
    }, ^YSVLCBlock {
        self->_selectedTracks = [tracks copy];
        return nil;
    });
}

- (NSArray<YSVLCTrack *> *)selectedTracks
{
    __block NSArray<YSVLCTrack *> *ret = nil;
    YSVLCLockEXE00(self->_lock, ^{
        ret = [self->_selectedTracks copy];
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

- (YSVLCBlock)setFinishedTracks:(NSArray<YSVLCTrack *> *)tracks
{
    if (tracks.count <= 0) {
        self->_finishedTracks = nil;
        return ^{};
    }
    YSVLCBlock b1 = ^{}, b2 = ^{};
    if (![tracks isEqualToArray:self->_finishedTracks]) {
        NSMutableArray<YSVLCTrack *> *audioTracks = [NSMutableArray array];
        NSMutableArray<YSVLCTrack *> *videoTracks = [NSMutableArray array];
        for (YSVLCTrack *obj in tracks) {
            if ([self->_selectedTracks containsObject:obj] &&
                ![self->_finishedTracks containsObject:obj]) {
                if (obj.type == YSVLCMediaTypeAudio) {
                    [audioTracks addObject:obj];
                } else if (obj.type == YSVLCMediaTypeVideo) {
                    [videoTracks addObject:obj];
                }
            }
        }
        self->_finishedTracks = tracks;
        if (audioTracks.count) {
            YSVLCDecodeLoop *decoder = self->_audioDecoder;
            b1 = ^{
                [decoder finish:audioTracks];
            };
        }
        if (videoTracks.count) {
            YSVLCDecodeLoop *decoder = self->_videoDecoder;
            b2 = ^{
                [decoder finish:videoTracks];
            };
        }
    }
    return ^{b1(); b2();};
}

#pragma mark - Control

- (BOOL)open
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCFrameOutputStateNone;
    }, ^YSVLCBlock {
        return [self setState:YSVLCFrameOutputStateOpening];
    }, ^BOOL(YSVLCBlock block) {
        block();
        return [self->_packetOutput open];
    });
}

- (BOOL)start
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCFrameOutputStateOpened;
    }, ^YSVLCBlock {
        return [self setState:YSVLCFrameOutputStateReading];
    }, ^BOOL(YSVLCBlock block) {
        block();
        return [self->_packetOutput resume];
    });
}

- (BOOL)close
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state != YSVLCFrameOutputStateClosed;
    }, ^YSVLCBlock {
        return [self setState:YSVLCFrameOutputStateClosed];
    }, ^BOOL(YSVLCBlock block) {
        block();
        [self->_packetOutput close];
        [self->_audioDecoder close];
        [self->_videoDecoder close];
        return YES;
    });
}

- (BOOL)pause:(YSVLCMediaType)type
{
    return YSVLCLockEXE00(self->_lock, ^{
        if (type == YSVLCMediaTypeAudio) {
            [self->_audioDecoder pause];
        } else if (type == YSVLCMediaTypeVideo) {
            [self->_videoDecoder pause];
        }
    });
}

- (BOOL)resume:(YSVLCMediaType)type
{
    return YSVLCLockEXE00(self->_lock, ^{
        if (type == YSVLCMediaTypeAudio) {
            [self->_audioDecoder resume];
        } else if (type == YSVLCMediaTypeVideo) {
            [self->_videoDecoder resume];
        }
    });
}

- (BOOL)seekable
{
    return [self->_packetOutput seekable];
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
    return [self->_packetOutput seekToTime:time toleranceBefor:toleranceBefor toleranceAfter:toleranceAfter result:^(CMTime time, NSError *error) {
        YSVLCStrongify(self)
        if (!error) {
            [self->_audioDecoder flush];
            [self->_videoDecoder flush];
        }
        if (result) {
            result(time, error);
        }
    }];
}

#pragma mark - YSVLCPacketOutputDelegate

- (void)packetOutput:(YSVLCPacketOutput *)packetOutput didChangeState:(YSVLCPacketOutputState)state
{
    YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        YSVLCBlock b1 = ^{}, b2 = ^{}, b3 = ^{};
        switch (state) {
            case YSVLCPacketOutputStateOpened: {
                b1 = [self setState:YSVLCFrameOutputStateOpened];
                int nb_a = 0, nb_v = 0;
                NSMutableArray *tracks = [NSMutableArray array];
                for (YSVLCTrack *obj in packetOutput.tracks) {
                    if (obj.type == YSVLCMediaTypeAudio && nb_a == 0) {
                        [tracks addObject:obj];
                        nb_a += 1;
                    } else if (obj.type == YSVLCMediaTypeVideo && nb_v == 0) {
                        [tracks addObject:obj];
                        nb_v += 1;
                    }
                    if (nb_a && nb_v) {
                        break;
                    }
                }
                self->_selectedTracks = [tracks copy];
                if (nb_a) {
                    [self->_audioDecoder open];
                }
                if (nb_v) {
                    [self->_videoDecoder open];
                }
            }
                break;
            case YSVLCPacketOutputStateReading:
                b1 = [self setState:YSVLCFrameOutputStateReading];
                break;
            case YSVLCPacketOutputStateSeeking:
                b1 = [self setState:YSVLCFrameOutputStateSeeking];
                break;
            case YSVLCPacketOutputStateFinished: {
                b1 = [self setFinishedTracks:self->_selectedTracks];
            }
                break;
            case YSVLCPacketOutputStateFailed:
                self->_flags.error = [packetOutput.error copy];
                b1 = [self setState:YSVLCFrameOutputStateFailed];
                break;
            default:
                break;
        }
        return ^{
            b1(); b2(); b3();
        };
    });
}

- (void)packetOutput:(YSVLCPacketOutput *)packetOutput didOutputPacket:(YSVLCPacket *)packet
{
    YSVLCLockEXE10(self->_lock, ^YSVLCBlock {
        YSVLCBlock b1 = ^{}, b2 = ^{};
        b1 = [self setFinishedTracks:packetOutput.finishedTracks];
        if ([self->_selectedTracks containsObject:packet.track]) {
            YSVLCDecodeLoop *decoder = nil;
            if (packet.track.type == YSVLCMediaTypeAudio) {
                decoder = self->_audioDecoder;
            } else if (packet.track.type == YSVLCMediaTypeVideo) {
                decoder = self->_videoDecoder;
            }
            b2 = ^{
                [decoder putPacket:packet];
            };
        }
        return ^{b1(); b2();};
    });
}

#pragma mark - YSVLCDecoderDelegate

- (void)decodeLoop:(YSVLCDecodeLoop *)decodeLoop didChangeState:(YSVLCDecodeLoopState)state
{
    
}

- (void)decodeLoop:(YSVLCDecodeLoop *)decodeLoop didChangeCapacity:(YSVLCCapacity)capacity
{
    __block YSVLCBlock finished = ^{};
    __block YSVLCMediaType type = YSVLCMediaTypeUnknown;
    YSVLCLockCondEXE11(self->_lock, ^BOOL {
        if (decodeLoop == self->_audioDecoder) {
            type = YSVLCMediaTypeAudio;
        } else if (decodeLoop == self->_videoDecoder) {
            type = YSVLCMediaTypeVideo;
        }
        return !YSVLCCapacityIsEqual(self->_capacities[type], capacity);
    }, ^YSVLCBlock {
        self->_capacityFlags[type] = YES;
        self->_capacities[type] = capacity;
        YSVLCCapacity ac = self->_capacities[YSVLCMediaTypeAudio];
        YSVLCCapacity vc = self->_capacities[YSVLCMediaTypeVideo];
        int size = ac.size + vc.size;
        BOOL enough = NO;
        if ((!self->_capacityFlags[YSVLCMediaTypeAudio] || YSVLCCapacityIsEnough(ac)) &&
            (!self->_capacityFlags[YSVLCMediaTypeVideo] || YSVLCCapacityIsEnough(vc))) {
            enough = YES;
        }
        if ((!self->_capacityFlags[YSVLCMediaTypeAudio] || YSVLCCapacityIsEmpty(ac)) &&
            (!self->_capacityFlags[YSVLCMediaTypeVideo] || YSVLCCapacityIsEmpty(vc)) &&
            self->_packetOutput.state == YSVLCPacketOutputStateFinished) {
            finished = [self setState:YSVLCFrameOutputStateFinished];
        }
        return ^{
            if (enough || (size > 15 * 1024 * 1024)) {
                [self->_packetOutput pause];
            } else {
                [self->_packetOutput resume];
            }
        };
    }, ^BOOL(YSVLCBlock block) {
        block();
        [self->_delegate frameOutput:self didChangeCapacity:capacity type:type];
        finished();
        return YES;
    });
}

- (void)decodeLoop:(YSVLCDecodeLoop *)decodeLoop didOutputFrames:(NSArray<__kindof YSVLCFrame *> *)frames needsDrop:(BOOL (^)(void))needsDrop
{
    [self->_delegate frameOutput:self didOutputFrames:frames needsDrop:needsDrop];
}

@end
