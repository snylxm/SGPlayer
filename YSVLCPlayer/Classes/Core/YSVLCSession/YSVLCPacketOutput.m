//
//  YSVLCURLSource.m
//  YSVLCPlayer
//
//  Created by Single on 2018/1/16.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCPacketOutput.h"
#import "YSVLCAsset+Internal.h"
#import "YSVLCOptions.h"
#import "YSVLCError.h"
#import "YSVLCMacro.h"
#import "YSVLCLock.h"

@interface YSVLCPacketOutput () <YSVLCDemuxableDelegate>

{
    struct {
        NSError *error;
        YSVLCPacketOutputState state;
    } _flags;
    struct {
        CMTime seekTime;
        CMTime seekToleranceBefor;
        CMTime seekToleranceAfter;
        YSVLCSeekResult seekResult;
    } _seekFlags;
}

@property (nonatomic, strong, readonly) NSLock *lock;
@property (nonatomic, strong, readonly) NSCondition *wakeup;
@property (nonatomic, strong, readonly) id<YSVLCDemuxable> demuxable;
@property (nonatomic, strong, readonly) NSOperationQueue *operationQueue;

@end

@implementation YSVLCPacketOutput

- (instancetype)initWithAsset:(YSVLCAsset *)asset
{
    if (self = [super init]) {
        self->_lock = [[NSLock alloc] init];
        self->_wakeup = [[NSCondition alloc] init];
        self->_demuxable = [asset newDemuxer];
        self->_demuxable.delegate = self;
        self->_demuxable.options = [YSVLCOptions sharedOptions].demuxer.copy;
    }
    return self;
}

- (void)dealloc
{
    YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return self->_flags.state != YSVLCPacketOutputStateClosed;
    }, ^YSVLCBlock {
        [self setState:YSVLCPacketOutputStateClosed];
        [self->_operationQueue cancelAllOperations];
        [self->_operationQueue waitUntilAllOperationsAreFinished];
        return nil;
    });
}

#pragma mark - Mapping

YSVLCGet0Map(CMTime, duration, self->_demuxable)
YSVLCGet0Map(NSDictionary *, metadata, self->_demuxable)
YSVLCGet0Map(NSArray<YSVLCTrack *> *, tracks, self->_demuxable)
YSVLCGet0Map(NSArray<YSVLCTrack *> *, finishedTracks, self->_demuxable)
YSVLCGet0Map(YSVLCDemuxerOptions *, options, self->_demuxable)
YSVLCSet1Map(void, setOptions, YSVLCDemuxerOptions *, self->_demuxable)

#pragma mark - Setter & Getter

- (YSVLCBlock)setState:(YSVLCPacketOutputState)state
{
    if (self->_flags.state == state) {
        return ^{};
    }
    self->_flags.state = state;
    [self->_wakeup lock];
    [self->_wakeup broadcast];
    [self->_wakeup unlock];
    return ^{
        [self->_delegate packetOutput:self didChangeState:state];
    };
}

- (YSVLCPacketOutputState)state
{
    __block YSVLCPacketOutputState ret = YSVLCPacketOutputStateNone;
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

#pragma mark - Control

- (BOOL)open
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCPacketOutputStateNone;
    }, ^YSVLCBlock {
        return [self setState:YSVLCPacketOutputStateOpening];
    }, ^BOOL(YSVLCBlock block) {
        block();
        NSOperation *operation = [[NSInvocationOperation alloc] initWithTarget:self selector:@selector(runningThread) object:nil];
        self->_operationQueue = [[NSOperationQueue alloc] init];
        self->_operationQueue.qualityOfService = NSQualityOfServiceUserInteractive;
        [self->_operationQueue addOperation:operation];
        return YES;
    });
}

- (BOOL)close
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state != YSVLCPacketOutputStateClosed;
    }, ^YSVLCBlock {
        return [self setState:YSVLCPacketOutputStateClosed];
    }, ^BOOL(YSVLCBlock block) {
        block();
        [self->_operationQueue cancelAllOperations];
//        [self->_operationQueue waitUntilAllOperationsAreFinished];
        return YES;
    });
}

- (BOOL)pause
{
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return
        self->_flags.state == YSVLCPacketOutputStateReading ||
        self->_flags.state == YSVLCPacketOutputStateSeeking;
    }, ^YSVLCBlock {
        return [self setState:YSVLCPacketOutputStatePaused];
    });
}

- (BOOL)resume
{
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return
        self->_flags.state == YSVLCPacketOutputStatePaused ||
        self->_flags.state == YSVLCPacketOutputStateOpened;
    }, ^YSVLCBlock {
        return [self setState:YSVLCPacketOutputStateReading];
    });
}

#pragma mark - Seeking

- (BOOL)seekable
{
    return [self->_demuxable seekable] == nil;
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
    if (![self seekable]) {
        return NO;
    }
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return
        self->_flags.state == YSVLCPacketOutputStateOpened ||
        self->_flags.state == YSVLCPacketOutputStateReading ||
        self->_flags.state == YSVLCPacketOutputStatePaused ||
        self->_flags.state == YSVLCPacketOutputStateSeeking ||
        self->_flags.state == YSVLCPacketOutputStateFinished;
    }, ^YSVLCBlock {
        YSVLCBlock b1 = ^{}, b2 = ^{};
        if (self->_seekFlags.seekResult) {
            CMTime lastSeekTime = self->_seekFlags.seekTime;
            YSVLCSeekResult lastSeekResult = self->_seekFlags.seekResult;
            b1 = ^{
                lastSeekResult(lastSeekTime,
                               YSVLCCreateError(YSVLCErrorCodePacketOutputCancelSeek,
                                             YSVLCActionCodePacketOutputSeek));
            };
        }
        self->_seekFlags.seekTime = time;
        self->_seekFlags.seekToleranceBefor = toleranceBefor;
        self->_seekFlags.seekToleranceAfter = toleranceAfter;
        self->_seekFlags.seekResult = [result copy];
        b2 = [self setState:YSVLCPacketOutputStateSeeking];
        return ^{
            b1(); b2();
        };
    });
}

#pragma mark - Threading

- (void)runningThread
{
    while (YES) {
        @autoreleasepool {
            [self->_lock lock];
            if (self->_flags.state == YSVLCPacketOutputStateNone ||
                self->_flags.state == YSVLCPacketOutputStateClosed ||
                self->_flags.state == YSVLCPacketOutputStateFailed) {
                [self->_lock unlock];
                break;
            } else if (self->_flags.state == YSVLCPacketOutputStateOpening) {
                [self->_lock unlock];
                NSError *error = [self->_demuxable open];
                [self->_lock lock];
                if (self->_flags.state != YSVLCPacketOutputStateOpening) {
                    [self->_lock unlock];
                    continue;
                }
                self->_flags.error = error;
                YSVLCBlock b1 = [self setState:error ? YSVLCPacketOutputStateFailed : YSVLCPacketOutputStateOpened];
                [self->_lock unlock];
                b1();
                continue;
            } else if (self->_flags.state == YSVLCPacketOutputStateOpened ||
                       self->_flags.state == YSVLCPacketOutputStatePaused ||
                       self->_flags.state == YSVLCPacketOutputStateFinished) {
                [self->_wakeup lock];
                [self->_lock unlock];
                [self->_wakeup wait];
                [self->_wakeup unlock];
                continue;
            } else if (self->_flags.state == YSVLCPacketOutputStateSeeking) {
                CMTime seekingTime = self->_seekFlags.seekTime;
                CMTime seekingToleranceBefor = self->_seekFlags.seekToleranceBefor;
                CMTime seekingToleranceAfter = self->_seekFlags.seekToleranceAfter;
                [self->_lock unlock];
                NSError *error = [self->_demuxable seekToTime:seekingTime toleranceBefor:seekingToleranceBefor toleranceAfter:seekingToleranceAfter];
                [self->_lock lock];
                if (self->_flags.state == YSVLCPacketOutputStateSeeking &&
                    CMTimeCompare(self->_seekFlags.seekTime, seekingTime) != 0) {
                    [self->_lock unlock];
                    continue;
                }
                YSVLCBlock b1 = ^{}, b2 = ^{};
                if (self->_seekFlags.seekResult) {
                    CMTime seekTime = self->_seekFlags.seekTime;
                    YSVLCSeekResult seek_result = self->_seekFlags.seekResult;
                    b1 = ^{
                        seek_result(seekTime, error);
                    };
                }
                if (self->_flags.state == YSVLCPacketOutputStateSeeking) {
                    b2 = [self setState:YSVLCPacketOutputStateReading];
                }
                self->_seekFlags.seekTime = kCMTimeZero;
                self->_seekFlags.seekToleranceBefor = kCMTimeInvalid;
                self->_seekFlags.seekToleranceAfter = kCMTimeInvalid;
                self->_seekFlags.seekResult = nil;
                [self->_lock unlock];
                b1(); b2();
                continue;
            } else if (self->_flags.state == YSVLCPacketOutputStateReading) {
                [self->_lock unlock];
                YSVLCPacket *packet = nil;
                NSError *error = [self->_demuxable nextPacket:&packet];
                if (error) {
                    YSVLCLockCondEXE10(self->_lock, ^BOOL {
                        return self->_flags.state == YSVLCPacketOutputStateReading;
                    }, ^YSVLCBlock{
                        return [self setState:YSVLCPacketOutputStateFinished];
                    });
                } else {
                    [self->_delegate packetOutput:self didOutputPacket:packet];
                    [packet unlock];
                }
                continue;
            }
        }
    }
    [self->_demuxable close];
}

#pragma mark - YSVLCDemuxableDelegate

- (BOOL)demuxableShouldAbortBlockingFunctions:(id<YSVLCDemuxable>)demuxable
{
    return YSVLCLockCondEXE00(self->_lock, ^BOOL {
        switch (self->_flags.state) {
            case YSVLCPacketOutputStateFinished:
            case YSVLCPacketOutputStateClosed:
            case YSVLCPacketOutputStateFailed:
                return YES;
            default:
                return NO;
        }
    }, nil);
}

@end
