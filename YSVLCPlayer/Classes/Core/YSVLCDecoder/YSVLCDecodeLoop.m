//
//  YSVLCDecodeLoop.m
//  YSVLCPlayer
//
//  Created by Single on 2018/1/19.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCDecodeLoop.h"
#import "YSVLCDecodeContext.h"
#import "YSVLCMacro.h"
#import "YSVLCLock.h"

@interface YSVLCDecodeLoop ()

{
    struct {
        YSVLCDecodeLoopState state;
    } _flags;
    YSVLCCapacity _capacity;
}

@property (nonatomic, copy, readonly) Class decoderClass;
@property (nonatomic, strong, readonly) NSLock *lock;
@property (nonatomic, strong, readonly) NSCondition *wakeup;
@property (nonatomic, strong, readonly) NSOperationQueue *operationQueue;
@property (nonatomic, strong, readonly) NSMutableDictionary<NSNumber *, YSVLCDecodeContext *> *contexts;

@end

@implementation YSVLCDecodeLoop

- (instancetype)initWithDecoderClass:(Class)decoderClass
{
    if (self = [super init]) {
        self->_decoderClass = decoderClass;
        self->_lock = [[NSLock alloc] init];
        self->_wakeup = [[NSCondition alloc] init];
        self->_capacity = YSVLCCapacityCreate();
        self->_contexts = [[NSMutableDictionary alloc] init];
        self->_operationQueue = [[NSOperationQueue alloc] init];
        self->_operationQueue.maxConcurrentOperationCount = 1;
        self->_operationQueue.qualityOfService = NSQualityOfServiceUserInteractive;
    }
    return self;
}

- (void)dealloc
{
    YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return self->_flags.state != YSVLCDecodeLoopStateClosed;
    }, ^YSVLCBlock {
        [self setState:YSVLCDecodeLoopStateClosed];
        [self->_contexts enumerateKeysAndObjectsUsingBlock:^(NSNumber *key, YSVLCDecodeContext *obj, BOOL *stop) {
            [obj destory];
        }];
        [self->_operationQueue cancelAllOperations];
        [self->_operationQueue waitUntilAllOperationsAreFinished];
        return nil;
    });
}

#pragma mark - Setter & Getter

- (YSVLCBlock)setState:(YSVLCDecodeLoopState)state
{
    if (self->_flags.state == state) {
        return ^{};
    }
    YSVLCDecodeLoopState previous = self->_flags.state;
    self->_flags.state = state;
    if (previous == YSVLCDecodeLoopStatePaused ||
        previous == YSVLCDecodeLoopStateStalled) {
        [self->_wakeup lock];
        [self->_wakeup broadcast];
        [self->_wakeup unlock];
    }
    return ^{
        [self->_delegate decodeLoop:self didChangeState:state];
    };
}

- (YSVLCDecodeLoopState)state
{
    __block YSVLCDecodeLoopState ret = YSVLCDecodeLoopStateNone;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_flags.state;
    });
    return ret;
}

- (YSVLCBlock)setCapacityIfNeeded
{
    __block YSVLCCapacity capacity = YSVLCCapacityCreate();
    [self->_contexts enumerateKeysAndObjectsUsingBlock:^(NSNumber *key, YSVLCDecodeContext *obj, BOOL *stop) {
        capacity = YSVLCCapacityMaximum(capacity, [obj capacity]);
    }];
    if (YSVLCCapacityIsEqual(capacity, self->_capacity)) {
        return ^{};
    }
    self->_capacity = capacity;
    return ^{
        [self->_delegate decodeLoop:self didChangeCapacity:capacity];
    };
}

#pragma mark - Context

- (YSVLCDecodeContext *)contextWithKey:(NSNumber *)key
{
    YSVLCDecodeContext *context = self->_contexts[key];
    if (!context) {
        context = [[YSVLCDecodeContext alloc] initWithDecoderClass:self->_decoderClass];
        context.options = self->_options;
        self->_contexts[key] = context;
    }
    return context;
}

- (YSVLCDecodeContext *)currentDecodeContext
{
    YSVLCDecodeContext *context = nil;
    CMTime minimum = kCMTimePositiveInfinity;
    for (NSNumber *key in self->_contexts) {
        YSVLCDecodeContext *obj = self->_contexts[key];
        if ([obj capacity].count == 0) {
            continue;
        }
        CMTime dts = obj.decodeTimeStamp;
        if (!CMTIME_IS_NUMERIC(dts)) {
            context = obj;
            break;
        }
        if (CMTimeCompare(dts, minimum) < 0) {
            minimum = dts;
            context = obj;
            continue;
        }
    }
    return context;
}

- (YSVLCDecodeContext *)currentPredecodeContext
{
    YSVLCDecodeContext *context = nil;
    for (NSNumber *key in self->_contexts) {
        YSVLCDecodeContext *obj = self->_contexts[key];
        if ([obj needsPredecode]) {
            context = obj;
            break;
        }
    }
    return context;
}

#pragma mark - Interface

- (BOOL)open
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCDecodeLoopStateNone;
    }, ^YSVLCBlock {
        return [self setState:YSVLCDecodeLoopStateDecoding];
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
        return
        self->_flags.state != YSVLCDecodeLoopStateNone &&
        self->_flags.state != YSVLCDecodeLoopStateClosed;
    }, ^YSVLCBlock {
        return [self setState:YSVLCDecodeLoopStateClosed];
    }, ^BOOL(YSVLCBlock block) {
        block();
        [self->_contexts enumerateKeysAndObjectsUsingBlock:^(NSNumber *key, YSVLCDecodeContext *obj, BOOL *stop) {
            [obj destory];
        }];
        [self->_operationQueue cancelAllOperations];
//        [self->_operationQueue waitUntilAllOperationsAreFinished];
        return YES;
    });
}

- (BOOL)pause
{
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return
        self->_flags.state != YSVLCDecodeLoopStateNone &&
        self->_flags.state == YSVLCDecodeLoopStateDecoding;
    }, ^YSVLCBlock {
        return [self setState:YSVLCDecodeLoopStatePaused];
    });
}

- (BOOL)resume
{
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return
        self->_flags.state != YSVLCDecodeLoopStateNone &&
        self->_flags.state == YSVLCDecodeLoopStatePaused;
    }, ^YSVLCBlock {
        return [self setState:YSVLCDecodeLoopStateDecoding];
    });
}

- (BOOL)flush
{
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return
        self->_flags.state != YSVLCDecodeLoopStateNone &&
        self->_flags.state != YSVLCDecodeLoopStateClosed;
    }, ^YSVLCBlock {
        [self->_contexts enumerateKeysAndObjectsUsingBlock:^(NSNumber *key, YSVLCDecodeContext *obj, BOOL *stop) {
            [obj setNeedsFlush];
        }];
        YSVLCBlock b1 = ^{};
        YSVLCBlock b2 = [self setCapacityIfNeeded];
        if (self->_flags.state == YSVLCDecodeLoopStateStalled) {
            b1 = [self setState:YSVLCDecodeLoopStateDecoding];
        }
        return ^{
            b1(); b2();
        };
    });
}

- (BOOL)finish:(NSArray<YSVLCTrack *> *)tracks
{
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return
        self->_flags.state != YSVLCDecodeLoopStateNone &&
        self->_flags.state != YSVLCDecodeLoopStateClosed;
    }, ^YSVLCBlock {
        for (YSVLCTrack *obj in tracks) {
            YSVLCDecodeContext *context = [self contextWithKey:@(obj.index)];
            [context markAsFinished];
        }
        YSVLCBlock b1 = ^{};
        YSVLCBlock b2 = [self setCapacityIfNeeded];
        if (self->_flags.state == YSVLCDecodeLoopStateStalled) {
            b1 = [self setState:YSVLCDecodeLoopStateDecoding];
        }
        return ^{
            b1(); b2();
        };
    });
}

- (BOOL)putPacket:(YSVLCPacket *)packet
{
    return YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return
        self->_flags.state != YSVLCDecodeLoopStateNone &&
        self->_flags.state != YSVLCDecodeLoopStateClosed;
    }, ^YSVLCBlock {
        YSVLCDecodeContext *context = [self contextWithKey:@(packet.track.index)];
        [context putPacket:packet];
        YSVLCBlock b1 = ^{};
        YSVLCBlock b2 = [self setCapacityIfNeeded];
        if (self->_flags.state == YSVLCDecodeLoopStatePaused && [context needsPredecode]) {
            [self->_wakeup lock];
            [self->_wakeup broadcast];
            [self->_wakeup unlock];
        } else if (self->_flags.state == YSVLCDecodeLoopStateStalled) {
            b1 = [self setState:YSVLCDecodeLoopStateDecoding];
        }
        return ^{
            b1(); b2();
        };
    });
}

#pragma mark - Thread

- (void)runningThread
{
    YSVLCBlock lock = ^{
        [self->_lock lock];
    };
    YSVLCBlock unlock = ^{
        [self->_lock unlock];
    };
    while (YES) {
        @autoreleasepool {
            [self->_lock lock];
            if (self->_flags.state == YSVLCDecodeLoopStateNone ||
                self->_flags.state == YSVLCDecodeLoopStateClosed) {
                [self->_lock unlock];
                break;
            } else if (self->_flags.state == YSVLCDecodeLoopStateStalled) {
                [self->_wakeup lock];
                [self->_lock unlock];
                [self->_wakeup wait];
                [self->_wakeup unlock];
                continue;
            } else if (self->_flags.state == YSVLCDecodeLoopStatePaused) {
                YSVLCDecodeContext *context = [self currentPredecodeContext];
                if (!context) {
                    [self->_wakeup lock];
                    [self->_lock unlock];
                    [self->_wakeup wait];
                    [self->_wakeup unlock];
                    continue;
                }
                [context predecode:lock unlock:unlock];
                [self->_lock unlock];
                continue;
            } else if (self->_flags.state == YSVLCDecodeLoopStateDecoding) {
                YSVLCDecodeContext *context = [self currentDecodeContext];
                if (!context) {
                    self->_flags.state = YSVLCDecodeLoopStateStalled;
                    [self->_lock unlock];
                    continue;
                }
                NSArray *objs = [context decode:lock unlock:unlock];
                [self->_lock unlock];
                // TODO: In special cases, use needsDrop to determine whether needs to discard frames. It is not implemented now for performance reasons.
                [self->_delegate decodeLoop:self didOutputFrames:objs needsDrop:nil];
                for (YSVLCFrame *obj in objs) {
                    [obj unlock];
                }
                [self->_lock lock];
                YSVLCBlock b1 = [self setCapacityIfNeeded];
                [self->_lock unlock];
                b1();
                continue;
            }
        }
    }
}

@end
