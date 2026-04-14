//
//  YSVLCDecodeContext.m
//  KTVMediaKitDemo
//
//  Created by Single on 2019/11/18.
//  Copyright © 2019 Single. All rights reserved.
//

#import "YSVLCDecodeContext.h"
#import "YSVLCPacket+Internal.h"
#import "YSVLCObjectQueue.h"
#import "YSVLCDecodable.h"

static YSVLCPacket *kFlushPacket = nil;
static YSVLCPacket *kFinishPacket = nil;
static NSInteger kMaxPredecoderCount = 2;

@interface YSVLCDecodeContextUnit : NSObject

@property (nonatomic, strong) NSArray *frames;
@property (nonatomic, strong) id<YSVLCDecodable> decoder;
@property (nonatomic, strong) YSVLCObjectQueue *packetQueue;
@property (nonatomic, strong) YSVLCCodecDescriptor *codecDescriptor;

@end

@implementation YSVLCDecodeContextUnit

- (void)dealloc
{
    for (YSVLCFrame *obj in self->_frames) {
        [obj unlock];
    }
    self->_frames = nil;
}

@end

@interface YSVLCDecodeContext ()

@property (nonatomic, readonly) BOOL needsFlush;
@property (nonatomic, readonly) NSInteger decodeIndex;
@property (nonatomic, readonly) NSInteger predecodeIndex;
@property (nonatomic, strong, readonly) Class decoderClass;
@property (nonatomic, strong, readonly) NSMutableArray<id<YSVLCDecodable>> *decoders;
@property (nonatomic, strong, readonly) NSMutableArray<YSVLCDecodeContextUnit *> *units;

@end

@implementation YSVLCDecodeContext

- (instancetype)initWithDecoderClass:(Class)decoderClass
{
    if (self = [super init]) {
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            kFlushPacket = [[YSVLCPacket alloc] init];
            kFinishPacket = [[YSVLCPacket alloc] init];
            [kFlushPacket lock];
            [kFinishPacket lock];
        });
        self->_needsFlush = NO;
        self->_decodeIndex = 0;
        self->_predecodeIndex = 0;
        self->_decoderClass = decoderClass;
        self->_decodeTimeStamp = kCMTimeInvalid;
        self->_units = [NSMutableArray array];
        self->_decoders = [NSMutableArray array];
    }
    return self;
}

- (YSVLCCapacity)capacity
{
    YSVLCCapacity capacity = YSVLCCapacityCreate();
    for (YSVLCDecodeContextUnit *obj in self->_units) {
        capacity = YSVLCCapacityAdd(capacity, obj.packetQueue.capacity);
    }
    return capacity;
}

- (void)putPacket:(YSVLCPacket *)packet
{
    YSVLCDecodeContextUnit *unit = self->_units.lastObject;
    if (![unit.codecDescriptor isEqualToDescriptor:packet.codecDescriptor]) {
        unit = [[YSVLCDecodeContextUnit alloc] init];
        unit.packetQueue = [[YSVLCObjectQueue alloc] init];
        unit.codecDescriptor = packet.codecDescriptor.copy;
        [self->_units addObject:unit];
    }
    [unit.packetQueue putObjectSync:packet];
}

- (BOOL)needsPredecode
{
    NSInteger count = 0;
    for (NSInteger i = self->_decodeIndex + 1; i < self->_units.count; i++) {
        if (count >= kMaxPredecoderCount) {
            return NO;
        }
        YSVLCDecodeContextUnit *unit = self->_units[i];
        YSVLCCodecDescriptor *cd = unit.codecDescriptor;
        if (cd.codecpar &&
            cd.codecpar->codec_type == AVMEDIA_TYPE_VIDEO &&
            (cd.codecpar->codec_id == AV_CODEC_ID_H264 ||
             cd.codecpar->codec_id == AV_CODEC_ID_H265)) {
            count += 1;
            if (unit.frames.count > 0) {
                continue;
            }
            self->_predecodeIndex = i;
            return unit.packetQueue.capacity.count > 0;
        }
    }
    return NO;
}

- (void)predecode:(YSVLCBlock)lock unlock:(YSVLCBlock)unlock
{
    YSVLCPacket *packet = nil;
    YSVLCDecodeContextUnit *unit = self->_units[self->_predecodeIndex];
    if ([unit.packetQueue getObjectAsync:&packet]) {
        [self setDecoderIfNeeded:unit];
        id<YSVLCDecodable> decoder = unit.decoder;
        unlock();
        NSArray *frames = [decoder decode:packet];
        lock();
        unit.frames = frames;
        [packet unlock];
    }
}

- (NSArray<YSVLCFrame *> *)decode:(YSVLCBlock)lock unlock:(YSVLCBlock)unlock
{
    NSMutableArray *frames = [NSMutableArray array];
    NSInteger index = 0;
    YSVLCPacket *packet = nil;
    YSVLCDecodeContextUnit *unit = nil;
    for (NSInteger i = 0; i < self->_units.count; i++) {
        YSVLCDecodeContextUnit *obj = self->_units[i];
        if ([obj.packetQueue getObjectAsync:&packet]) {
            index = i;
            unit = obj;
            break;
        }
    }
    NSAssert(packet, @"Invalid Packet.");
    if (packet == kFlushPacket) {
        self->_needsFlush = NO;
        self->_decodeIndex = 0;
        self->_predecodeIndex = 0;
        self->_decodeTimeStamp = kCMTimeInvalid;
        [self->_units removeObjectAtIndex:0];
    } else if (packet == kFinishPacket) {
        [self->_units removeLastObject];
        for (NSInteger i = self->_decodeIndex; i < self->_units.count; i++) {
            YSVLCDecodeContextUnit *obj = self->_units[i];
            [frames addObjectsFromArray:obj.frames];
            [frames addObjectsFromArray:[obj.decoder finish]];
            [self removeDecoderIfNeeded:obj];
        }
        [self->_units removeAllObjects];
    } else {
        self->_decodeTimeStamp = packet.decodeTimeStamp;
        if (self->_decodeIndex < index) {
            for (NSInteger i = self->_decodeIndex; i < MIN(index, self->_units.count); i++) {
                YSVLCDecodeContextUnit *obj = self->_units[i];
                [frames addObjectsFromArray:obj.frames];
                [frames addObjectsFromArray:[obj.decoder finish]];
                [self removeDecoderIfNeeded:obj];
            }
            [frames addObjectsFromArray:unit.frames];
            unit.frames = nil;
            self->_decodeIndex = index;
        }
        [self setDecoderIfNeeded:unit];
        id<YSVLCDecodable> decoder = unit.decoder;
        unlock();
        [frames addObjectsFromArray:[decoder decode:packet]];
        lock();
        [packet unlock];
    }
    if (self->_needsFlush) {
        for (YSVLCFrame *obj in frames) {
            [obj unlock];
        }
        [frames removeAllObjects];
    }
    return frames.count ? frames.copy : nil;
}

- (void)setNeedsFlush
{
    self->_needsFlush = YES;
    for (YSVLCDecodeContextUnit *obj in self->_units) {
        [self removeDecoderIfNeeded:obj];
    }
    [self->_units removeAllObjects];
    YSVLCDecodeContextUnit *unit = [[YSVLCDecodeContextUnit alloc] init];
    unit.packetQueue = [[YSVLCObjectQueue alloc] init];
    unit.codecDescriptor = [[YSVLCCodecDescriptor alloc] init];
    [unit.packetQueue putObjectSync:kFlushPacket];
    [self->_units addObject:unit];
}

- (void)markAsFinished
{
    YSVLCDecodeContextUnit *unit = [[YSVLCDecodeContextUnit alloc] init];
    unit.packetQueue = [[YSVLCObjectQueue alloc] init];
    unit.codecDescriptor = [[YSVLCCodecDescriptor alloc] init];
    [unit.packetQueue putObjectSync:kFinishPacket];
    [self->_units addObject:unit];
}

- (void)destory
{
    [self->_units removeAllObjects];
}

- (void)setDecoderIfNeeded:(YSVLCDecodeContextUnit *)unit
{
    if (!unit.decoder) {
        if (self->_decoders.count) {
            unit.decoder = self->_decoders.lastObject;
            [unit.decoder flush];
            [self->_decoders removeLastObject];
        } else {
            unit.decoder = [[self->_decoderClass alloc] init];
            unit.decoder.options = self->_options;
        }
    }
}

- (void)removeDecoderIfNeeded:(YSVLCDecodeContextUnit *)unit
{
    if (unit.decoder) {
        [self->_decoders addObject:unit.decoder];
        unit.decoder = nil;
    }
}

@end
