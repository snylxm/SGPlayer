//
//  YSVLCMutilDemuxer.m
//  YSVLCPlayer
//
//  Created by Single on 2018/11/16.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCMutilDemuxer.h"
#import "YSVLCError.h"

@interface YSVLCMutilDemuxer ()

@property (nonatomic, strong, readonly) NSArray<id<YSVLCDemuxable>> *demuxers;
@property (nonatomic, strong, readonly) NSMutableArray<YSVLCTrack *> *finishedTracksInternal;
@property (nonatomic, strong, readonly) NSMutableArray<id<YSVLCDemuxable>> *finishedDemuxers;
@property (nonatomic, strong, readonly) NSMutableDictionary<NSString *, NSValue *> *timeStamps;

@end

@implementation YSVLCMutilDemuxer

@synthesize tracks = _tracks;
@synthesize duration = _duration;
@synthesize metadata = _metadata;

- (instancetype)initWithDemuxables:(NSArray<id<YSVLCDemuxable>> *)demuxables
{
    if (self = [super init]) {
        self->_demuxers = demuxables;
        self->_finishedDemuxers = [NSMutableArray array];
        self->_finishedTracksInternal = [NSMutableArray array];
    }
    return self;
}

#pragma mark - Setter & Getter

- (void)setDelegate:(id<YSVLCDemuxableDelegate>)delegate
{
    for (id<YSVLCDemuxable> obj in self->_demuxers) {
        obj.delegate = delegate;
    }
}

- (id<YSVLCDemuxableDelegate>)delegate
{
    return self->_demuxers.firstObject.delegate;
}

- (void)setOptions:(YSVLCDemuxerOptions *)options
{
    for (id<YSVLCDemuxable> obj in self->_demuxers) {
        obj.options = options;
    }
}

- (YSVLCDemuxerOptions *)options
{
    return self->_demuxers.firstObject.options;
}

- (NSArray<YSVLCTrack *> *)finishedTracks
{
    return self->_finishedTracksInternal.copy;
}

#pragma mark - Control

- (id<YSVLCDemuxable>)sharedDemuxer
{
    return nil;
}

- (NSError *)open
{
    for (id<YSVLCDemuxable> obj in self->_demuxers) {
        NSError *error = [obj open];
        if (error) {
            return error;
        }
    }
    CMTime duration = kCMTimeZero;
    NSMutableArray<YSVLCTrack *> *tracks = [NSMutableArray array];
    for (id<YSVLCDemuxable> obj in self->_demuxers) {
        NSAssert(CMTIME_IS_VALID(obj.duration), @"Invalid Duration.");
        duration = CMTimeMaximum(duration, obj.duration);
        [tracks addObjectsFromArray:obj.tracks];
    }
    self->_duration = duration;
    self->_tracks = [tracks copy];
    NSMutableArray<NSNumber *> *indexes = [NSMutableArray array];
    for (YSVLCTrack *obj in self->_tracks) {
        NSAssert(![indexes containsObject:@(obj.index)], @"Invalid Track Indexes");
        [indexes addObject:@(obj.index)];
    }
    self->_timeStamps = [NSMutableDictionary dictionary];
    return nil;
}

- (NSError *)close
{
    for (id<YSVLCDemuxable> obj in self->_demuxers) {
        NSError *error = [obj close];
        if (error) {
            return error;
        }
    }
    return nil;
}

- (NSError *)seekable
{
    for (id<YSVLCDemuxable> obj in self->_demuxers) {
        NSError *error = [obj seekable];
        if (error) {
            return error;
        }
    }
    return nil;
}

- (NSError *)seekToTime:(CMTime)time
{
    return [self seekToTime:time toleranceBefor:kCMTimeInvalid toleranceAfter:kCMTimeInvalid];
}

- (NSError *)seekToTime:(CMTime)time toleranceBefor:(CMTime)toleranceBefor toleranceAfter:(CMTime)toleranceAfter
{
    if (!CMTIME_IS_NUMERIC(time)) {
        return YSVLCCreateError(YSVLCErrorCodeInvlidTime, YSVLCActionCodeFormatSeekFrame);
    }
    for (id<YSVLCDemuxable> obj in self->_demuxers) {
        NSError *error = [obj seekToTime:time toleranceBefor:toleranceBefor toleranceAfter:toleranceAfter];
        if (error) {
            return error;
        }
    }
    [self->_timeStamps removeAllObjects];
    [self->_finishedDemuxers removeAllObjects];
    [self->_finishedTracksInternal removeAllObjects];
    return nil;
}

- (NSError *)nextPacket:(YSVLCPacket **)packet
{
    NSError *error = nil;
    while (YES) {
        id<YSVLCDemuxable> demuxable = nil;
        CMTime minimumTime = kCMTimePositiveInfinity;
        for (id<YSVLCDemuxable> obj in self->_demuxers) {
            if ([self->_finishedDemuxers containsObject:obj]) {
                continue;
            }
            NSString *key = [NSString stringWithFormat:@"%p", obj];
            NSValue *value = [self->_timeStamps objectForKey:key];
            if (!value) {
                demuxable = obj;
                break;
            }
            CMTime time = kCMTimePositiveInfinity;
            [value getValue:&time];
            if (CMTimeCompare(time, minimumTime) < 0) {
                minimumTime = time;
                demuxable = obj;
            }
        }
        if (!demuxable) {
            return YSVLCCreateError(YSVLCErrorCodeDemuxerEndOfFile, YSVLCActionCodeMutilDemuxerNext);
        }
        error = [demuxable nextPacket:packet];
        if (error) {
            if (error.code == YSVLCErrorImmediateExitRequested) {
                break;
            }
            [self->_finishedDemuxers addObject:demuxable];
            [self->_finishedTracksInternal addObjectsFromArray:demuxable.tracks];
            continue;
        }
        CMTime decodeTimeStamp = (*packet).decodeTimeStamp;
        NSString *key = [NSString stringWithFormat:@"%p", demuxable];
        NSValue *value = [NSValue value:&decodeTimeStamp withObjCType:@encode(CMTime)];
        [self->_timeStamps setObject:value forKey:key];
        break;
    }
    return error;
}

@end
