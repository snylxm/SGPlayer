//
//  YSVLCAudioDecoder.m
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/8/16.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCAudioDecoder.h"
#import "YSVLCFrame+Internal.h"
#import "YSVLCPacket+Internal.h"
#import "YSVLCDescriptor+Internal.h"
#import "YSVLCAudioFormatter.h"
#import "YSVLCCodecContext.h"
#import "YSVLCAudioFrame.h"
#import "YSVLCSonic.h"

@interface YSVLCAudioDecoder ()

{
    struct {
        BOOL needsAlignment;
        BOOL needsResetSonic;
        BOOL sessionFinished;
        int64_t nextTimeStamp;
        CMTime lastEndTimeStamp;
    } _flags;
}

@property (nonatomic, strong, readonly) YSVLCSonic *sonic;
@property (nonatomic, strong, readonly) YSVLCAudioFormatter *formatter;
@property (nonatomic, strong, readonly) YSVLCCodecContext *codecContext;
@property (nonatomic, strong, readonly) YSVLCCodecDescriptor *codecDescriptor;
@property (nonatomic, strong, readonly) YSVLCAudioDescriptor *audioDescriptor;

@end

@implementation YSVLCAudioDecoder

@synthesize options = _options;

- (void)dealloc
{
    [self destroy];
}

- (void)setup
{
    self->_flags.nextTimeStamp = 0;
    self->_flags.needsAlignment = YES;
    self->_flags.needsResetSonic = YES;
    self->_codecContext = [[YSVLCCodecContext alloc] initWithTimebase:self->_codecDescriptor.timebase
                                                          codecpar:self->_codecDescriptor.codecpar
                                                    frameGenerator:^__kindof YSVLCFrame *{
        return [YSVLCAudioFrame frame];
    }];
    self->_codecContext.options = self->_options;
    [self->_codecContext open];
}

- (void)destroy
{
    self->_flags.nextTimeStamp = 0;
    self->_flags.needsAlignment = YES;
    self->_flags.needsResetSonic = YES;
    self->_flags.sessionFinished = NO;
    self->_flags.lastEndTimeStamp = kCMTimeInvalid;
    [self->_codecContext close];
    self->_codecContext = nil;
    self->_audioDescriptor = nil;
    self->_formatter = nil;
}

#pragma mark - Control

- (void)flush
{
    self->_flags.nextTimeStamp = 0;
    self->_flags.needsAlignment = YES;
    self->_flags.needsResetSonic = YES;
    self->_flags.sessionFinished = NO;
    self->_flags.lastEndTimeStamp = kCMTimeInvalid;
    [self->_codecContext flush];
    [self->_formatter flush];
}

- (NSArray<__kindof YSVLCFrame *> *)decode:(YSVLCPacket *)packet
{
    NSMutableArray *frames = [NSMutableArray array];
    YSVLCCodecDescriptor *cd = packet.codecDescriptor;
    NSAssert(cd, @"Invalid codec descriptor.");
    BOOL isEqual = [cd isEqualToDescriptor:self->_codecDescriptor];
    BOOL isEqualCodec = [cd isEqualCodecContextToDescriptor:self->_codecDescriptor];
    if (!isEqual) {
        NSArray<YSVLCFrame *> *objs = [self finish];
        for (YSVLCFrame *obj in objs) {
            [frames addObject:obj];
        }
        self->_codecDescriptor = [cd copy];
        if (isEqualCodec) {
            [self flush];
        } else {
            [self destroy];
            [self setup];
        }
    }
    if (self->_flags.sessionFinished) {
        return nil;
    }
    [cd fillToDescriptor:self->_codecDescriptor];
    if (packet.flags & YSVLCDataFlagPadding) {
        YSVLCAudioDescriptor *ad = self->_audioDescriptor;
        if (ad == nil) {
            ad = [[YSVLCAudioDescriptor alloc] init];
        }
        CMTime start = packet.timeStamp;
        CMTime duration = packet.duration;
        int nb_samples = (int)CMTimeConvertScale(duration, ad.sampleRate, kCMTimeRoundingMethod_RoundTowardZero).value;
        if (nb_samples > 0) {
            duration = CMTimeMake(nb_samples, ad.sampleRate);
            YSVLCAudioFrame *obj = [YSVLCAudioFrame frameWithDescriptor:ad numberOfSamples:nb_samples];
            YSVLCCodecDescriptor *cd = [[YSVLCCodecDescriptor alloc] init];
            cd.track = packet.track;
            cd.metadata = packet.metadata;
            [obj setCodecDescriptor:cd];
            [obj fillWithTimeStamp:start decodeTimeStamp:start duration:duration];
            [frames addObject:obj];
        }
    } else {
        NSArray<YSVLCFrame *> *objs = [self processPacket:packet];
        for (YSVLCFrame *obj in objs) {
            [frames addObject:obj];
        }
    }
    if (frames.count > 0) {
        YSVLCFrame *obj = frames.lastObject;
        self->_flags.lastEndTimeStamp = CMTimeAdd(obj.timeStamp, obj.duration);
    }
    return frames;
}

- (NSArray<__kindof YSVLCFrame *> *)finish
{
    if (self->_flags.sessionFinished) {
        return nil;
    }
    NSArray<YSVLCFrame *> *frames = [self processPacket:nil];
    if (frames.count > 0) {
        self->_flags.lastEndTimeStamp = CMTimeAdd(frames.lastObject.timeStamp, frames.lastObject.duration);
    }
    CMTime lastEnd = self->_flags.lastEndTimeStamp;
    CMTimeRange timeRange = self->_codecDescriptor.timeRange;
    if (CMTIME_IS_NUMERIC(lastEnd) &&
        CMTIME_IS_NUMERIC(timeRange.start) &&
        CMTIME_IS_NUMERIC(timeRange.duration)) {
        CMTime end = CMTimeRangeGetEnd(timeRange);
        CMTime duration = CMTimeSubtract(end, lastEnd);
        YSVLCAudioDescriptor *ad = self->_audioDescriptor;
        int nb_samples = (int)CMTimeConvertScale(duration, ad.sampleRate, kCMTimeRoundingMethod_RoundTowardZero).value;
        if (nb_samples > 0) {
            duration = CMTimeMake(nb_samples, ad.sampleRate);
            YSVLCAudioFrame *obj = [YSVLCAudioFrame frameWithDescriptor:ad numberOfSamples:nb_samples];
            YSVLCCodecDescriptor *cd = [[YSVLCCodecDescriptor alloc] init];
            cd.track = self->_codecDescriptor.track;
            cd.metadata = self->_codecDescriptor.metadata;
            [obj setCodecDescriptor:cd];
            [obj fillWithTimeStamp:lastEnd decodeTimeStamp:lastEnd duration:duration];
            NSMutableArray<YSVLCFrame *> *newFrames = [NSMutableArray arrayWithArray:frames];
            [newFrames addObject:obj];
            frames = [newFrames copy];
        }
    }
    return frames;
}

#pragma mark - Process

- (NSArray<__kindof YSVLCFrame *> *)processPacket:(YSVLCPacket *)packet
{
    if (!self->_codecContext || !self->_codecDescriptor) {
        return nil;
    }
    YSVLCCodecDescriptor *cd = self->_codecDescriptor;
    NSArray *frames = [self->_codecContext decode:packet];
    frames = [self processFrames:frames done:!packet];
    frames = [self clipFrames:frames timeRange:cd.timeRange];
    frames = [self formatFrames:frames];
    return frames;
}

- (NSArray<__kindof YSVLCFrame *> *)processFrames:(NSArray<__kindof YSVLCFrame *> *)frames done:(BOOL)done
{
    NSMutableArray<__kindof YSVLCFrame *> *ret = [NSMutableArray array];
    for (YSVLCAudioFrame *obj in frames) {
        AVFrame *frame = obj.core;
        if (self->_audioDescriptor == nil) {
            self->_audioDescriptor = [[YSVLCAudioDescriptor alloc] initWithFrame:frame];
        }
        self->_flags.nextTimeStamp = frame->best_effort_timestamp + frame->duration;
        YSVLCAudioDescriptor *ad = self->_audioDescriptor;
        YSVLCCodecDescriptor *cd = self->_codecDescriptor;
        if (CMTimeCompare(cd.scale, CMTimeMake(1, 1)) != 0) {
            if (self->_flags.needsResetSonic) {
                self->_flags.needsResetSonic = NO;
                self->_sonic = [[YSVLCSonic alloc] initWithDescriptor:ad];
                self->_sonic.speed = 1.0 / CMTimeGetSeconds(cd.scale);
                [self->_sonic open];
            }
            int64_t input = av_rescale_q(self->_sonic.samplesInput, av_make_q(1, ad.sampleRate), cd.timebase);
            int64_t pts = frame->best_effort_timestamp - input;
            if ([self->_sonic write:frame->data nb_samples:frame->nb_samples]) {
                [ret addObject:[self readSonicFrame:pts]];
            }
            [obj unlock];
        } else {
            [obj setCodecDescriptor:[cd copy]];
            [obj fill];
            [ret addObject:obj];
        }
    }
    if (done) {
        YSVLCAudioDescriptor *ad = self->_audioDescriptor;
        YSVLCCodecDescriptor *cd = self->_codecDescriptor;
        int64_t input = av_rescale_q(self->_sonic.samplesInput, av_make_q(1, ad.sampleRate), cd.timebase);
        int64_t pts = self->_flags.nextTimeStamp - input;
        if ([self->_sonic flush]) {
            [ret addObject:[self readSonicFrame:pts]];
        }
    }
    return ret;
}

- (NSArray<__kindof YSVLCFrame *> *)clipFrames:(NSArray<__kindof YSVLCFrame *> *)frames timeRange:(CMTimeRange)timeRange
{
    if (frames.count <= 0) {
        return nil;
    }
    if (!YSVLCCMTimeIsValid(timeRange.start, NO)) {
        return frames;
    }
    NSMutableArray *ret = [NSMutableArray array];
    for (YSVLCAudioFrame *obj in frames) {
        if (CMTimeCompare(obj.timeStamp, timeRange.start) < 0) {
            [obj unlock];
            continue;
        }
        if (YSVLCCMTimeIsValid(timeRange.duration, NO) &&
            CMTimeCompare(obj.timeStamp, CMTimeRangeGetEnd(timeRange)) >= 0) {
            [obj unlock];
            continue;
        }
        YSVLCAudioDescriptor *ad = obj.descriptor;
        if (self->_flags.needsAlignment) {
            self->_flags.needsAlignment = NO;
            CMTime start = timeRange.start;
            CMTime duration = CMTimeSubtract(obj.timeStamp, start);
            int nb_samples = (int)CMTimeConvertScale(duration, ad.sampleRate, kCMTimeRoundingMethod_RoundTowardZero).value;
            if (nb_samples > 0) {
                duration = CMTimeMake(nb_samples, ad.sampleRate);
                YSVLCAudioFrame *obj1 = [YSVLCAudioFrame frameWithDescriptor:ad numberOfSamples:nb_samples];
                YSVLCCodecDescriptor *cd = [[YSVLCCodecDescriptor alloc] init];
                cd.track = obj.track;
                cd.metadata = obj.metadata;
                [obj1 setCodecDescriptor:cd];
                [obj1 fillWithTimeStamp:start decodeTimeStamp:start duration:duration];
                [ret addObject:obj1];
            }
        }
        if (YSVLCCMTimeIsValid(timeRange.duration, NO)) {
            CMTime start = obj.timeStamp;
            CMTime duration = CMTimeSubtract(CMTimeRangeGetEnd(timeRange), start);
            int nb_samples = (int)CMTimeConvertScale(duration, ad.sampleRate, kCMTimeRoundingMethod_RoundTowardZero).value;
            if (nb_samples < obj.numberOfSamples) {
                self->_flags.sessionFinished = YES;
                duration = CMTimeMake(nb_samples, ad.sampleRate);
                YSVLCAudioFrame *obj1 = [YSVLCAudioFrame frameWithDescriptor:ad numberOfSamples:nb_samples];
                for (int i = 0; i < ad.numberOfPlanes; i++) {
                    memcpy(obj1.core->data[i], obj.core->data[i], obj1.core->linesize[i]);
                }
                YSVLCCodecDescriptor *cd = [[YSVLCCodecDescriptor alloc] init];
                cd.track = obj.track;
                cd.metadata = obj.metadata;
                [obj1 setCodecDescriptor:cd];
                [obj1 fillWithTimeStamp:start decodeTimeStamp:start duration:duration];
                [ret addObject:obj1];
                [obj unlock];
                continue;
            } else if (nb_samples == obj.numberOfSamples) {
                self->_flags.sessionFinished = YES;
            }
        }
        [ret addObject:obj];
    }
    return ret;
}

- (NSArray<__kindof YSVLCFrame *> *)formatFrames:(NSArray<__kindof YSVLCFrame *> *)frames
{
    NSArray<YSVLCAudioDescriptor *> *descriptors = self->_options.supportedAudioDescriptors;
    if (descriptors.count <= 0) {
        return frames;
    }
    NSMutableArray *ret = [NSMutableArray array];
    for (YSVLCAudioFrame *obj in frames) {
        BOOL supported = NO;
        for (YSVLCAudioDescriptor *descriptor in descriptors) {
            if ([obj.descriptor isEqualToDescriptor:descriptor]) {
                supported = YES;
                break;
            }
        }
        if (supported) {
            [ret addObject:obj];
            continue;
        }
        if (!self->_formatter) {
            self->_formatter = [[YSVLCAudioFormatter alloc] init];
            self->_formatter.descriptor = descriptors.firstObject;
        }
        YSVLCAudioFrame *newObj = [self->_formatter format:obj];
        if (newObj) {
            [ret addObject:newObj];
        }
    }
    return ret;
}

- (YSVLCAudioFrame *)readSonicFrame:(int64_t)pts
{
    int nb_samples = [self->_sonic samplesAvailable];
    YSVLCAudioDescriptor *ad = self->_audioDescriptor;
    YSVLCCodecDescriptor *cd = self->_codecDescriptor;
    CMTime start = CMTimeMake(pts * cd.timebase.num, cd.timebase.den);
    CMTime duration = CMTimeMake(nb_samples, ad.sampleRate);
    start = [cd convertTimeStamp:start];
    YSVLCAudioFrame *obj = [YSVLCAudioFrame frameWithDescriptor:ad numberOfSamples:nb_samples];
    [self->_sonic read:obj.core->data nb_samples:nb_samples];
    YSVLCCodecDescriptor *cd1 = [[YSVLCCodecDescriptor alloc] init];
    cd1.track = cd.track;
    cd1.metadata = cd.metadata;
    [obj setCodecDescriptor:cd1];
    [obj fillWithTimeStamp:start decodeTimeStamp:start duration:duration];
    return obj;
}

@end
