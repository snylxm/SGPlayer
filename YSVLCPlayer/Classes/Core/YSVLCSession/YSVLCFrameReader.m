//
//  YSVLCFrameReader.m
//  YSVLCPlayer
//
//  Created by Single on 2019/11/12.
//  Copyright © 2019 single. All rights reserved.
//

#import "YSVLCFrameReader.h"
#import "YSVLCAsset+Internal.h"
#import "YSVLCAudioDecoder.h"
#import "YSVLCVideoDecoder.h"
#import "YSVLCObjectQueue.h"
#import "YSVLCDecodable.h"
#import "YSVLCOptions.h"
#import "YSVLCMacro.h"
#import "YSVLCError.h"
#import "YSVLCLock.h"

@interface YSVLCFrameReader () <YSVLCDemuxableDelegate>

{
    struct {
        BOOL noMorePacket;
    } _flags;
}

@property (nonatomic, strong, readonly) id<YSVLCDemuxable> demuxer;
@property (nonatomic, strong, readonly) YSVLCObjectQueue *frameQueue;
@property (nonatomic, strong, readonly) NSMutableDictionary<NSNumber *, id<YSVLCDecodable>> *decoders;

@end

@implementation YSVLCFrameReader

@synthesize selectedTracks = _selectedTracks;

- (instancetype)initWithAsset:(YSVLCAsset *)asset
{
    if (self = [super init]) {
        self->_demuxer = [asset newDemuxer];
        self->_demuxer.delegate = self;
        self->_demuxer.options = [YSVLCOptions sharedOptions].demuxer.copy;
        self->_decoderOptions = [YSVLCOptions sharedOptions].decoder.copy;
    }
    return self;
}

- (void)dealloc
{
    [self close];
}

#pragma mark - Mapping

YSVLCGet0Map(CMTime, duration, self->_demuxer)
YSVLCGet0Map(NSError *, seekable, self->_demuxer);
YSVLCGet0Map(NSDictionary *, metadata, self->_demuxer)
YSVLCGet0Map(YSVLCDemuxerOptions *, options, self->_demuxer)
YSVLCGet0Map(NSArray<YSVLCTrack *> *, tracks, self->_demuxer)
YSVLCGet00Map(YSVLCDemuxerOptions *,demuxerOptions, options, self->_demuxer)
YSVLCSet11Map(void, setDemuxerOptions, setOptions, YSVLCDemuxerOptions *, self->_demuxer)

#pragma mark - Setter & Getter

- (NSArray<YSVLCTrack *> *)selectedTracks
{
    return [self->_selectedTracks copy];
}

- (void)setDecoderOptions:(YSVLCDecoderOptions *)decoderOptions
{
    self->_decoderOptions = decoderOptions;
    for (id<YSVLCDecodable> obj in self->_decoders.allValues) {
        obj.options = decoderOptions;
    }
}

#pragma mark - Control

- (NSError *)open
{
    NSError *error = [self->_demuxer open];
    if (!error) {
        self->_selectedTracks = [self->_demuxer.tracks copy];
        self->_decoders = [[NSMutableDictionary alloc] init];
        self->_frameQueue = [[YSVLCObjectQueue alloc] init];
        self->_frameQueue.shouldSortObjects = YES;
    }
    return error;
}

- (NSError *)close
{
    self->_decoders = nil;
    self->_frameQueue = nil;
    return [self->_demuxer close];
}

- (NSError *)seekToTime:(CMTime)time
{
    return [self seekToTime:time toleranceBefor:kCMTimeInvalid toleranceAfter:kCMTimeInvalid];
}

- (NSError *)seekToTime:(CMTime)time toleranceBefor:(CMTime)toleranceBefor toleranceAfter:(CMTime)toleranceAfter
{
    NSError *error = [self->_demuxer seekToTime:time toleranceBefor:toleranceBefor toleranceAfter:toleranceAfter];
    if (!error) {
        for (id<YSVLCDecodable> obj in self->_decoders.allValues) {
            [obj flush];
        }
        [self->_frameQueue flush];
        self->_flags.noMorePacket = NO;
    }
    return error;
}

- (NSError *)selectTracks:(NSArray<YSVLCTrack *> *)tracks
{
    self->_selectedTracks = [tracks copy];
    return nil;
}

- (NSError *)nextFrame:(__kindof YSVLCFrame **)frame
{
    NSError *err= nil;
    __kindof YSVLCFrame *ret = nil;
    while (!ret && !err) {
        if ([self->_frameQueue getObjectAsync:&ret]) {
            continue;
        }
        if (self->_flags.noMorePacket) {
            err = YSVLCCreateError(YSVLCErrorCodeDemuxerEndOfFile, YSVLCActionCodeNextFrame);
            continue;
        }
        YSVLCPacket *packet = nil;
        [self->_demuxer nextPacket:&packet];
        NSArray<__kindof YSVLCFrame *> *objs = nil;
        if (packet) {
            if (![self->_selectedTracks containsObject:packet.track]) {
                [packet unlock];
                continue;
            }
            id<YSVLCDecodable> decoder = [self->_decoders objectForKey:@(packet.track.index)];
            if (!decoder) {
                if (packet.track.type == YSVLCMediaTypeAudio) {
                    decoder = [[YSVLCAudioDecoder alloc] init];
                }
                if (packet.track.type == YSVLCMediaTypeVideo) {
                    decoder = [[YSVLCVideoDecoder alloc] init];
                }
                if (decoder) {
                    decoder.options = self->_decoderOptions;
                    [self->_decoders setObject:decoder forKey:@(packet.track.index)];
                }
            }
            objs = [decoder decode:packet];
            [packet unlock];
        } else {
            NSMutableArray<__kindof YSVLCFrame *> *mObjs = [NSMutableArray array];
            for (id<YSVLCDecodable> decoder in self->_decoders.allValues) {
                [mObjs addObjectsFromArray:[decoder finish]];
            }
            objs = [mObjs copy];
            self->_flags.noMorePacket = YES;
        }
        for (id<YSVLCData> obj in objs) {
            [self->_frameQueue putObjectSync:obj];
            [obj unlock];
        }
    }
    if (ret) {
        if (frame) {
            *frame = ret;
        } else {
            [ret unlock];
        }
    }
    return err;
}

#pragma mark - YSVLCDemuxableDelegate

- (BOOL)demuxableShouldAbortBlockingFunctions:(id<YSVLCDemuxable>)demuxable
{
    if ([self->_delegate respondsToSelector:@selector(demuxableShouldAbortBlockingFunctions:)]) {
        return [self->_delegate frameReaderShouldAbortBlockingFunctions:self];
    }
    return NO;
}

@end
