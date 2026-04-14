//
//  YSVLCAudioFormatter.m
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/30.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCAudioFormatter.h"
#import "YSVLCFrame+Internal.h"
#import "YSVLCSWResample.h"

@interface YSVLCAudioFormatter ()

@property (nonatomic, readonly) YSVLCTrack *track;
@property (nonatomic, readonly) CMTime nextTimeStamp;
@property (nonatomic, strong, readonly) YSVLCSWResample *context;

@end

@implementation YSVLCAudioFormatter

- (instancetype)init
{
    if (self = [super init]) {
        [self flush];
    }
    return self;
}

- (YSVLCAudioFrame *)format:(YSVLCAudioFrame *)frame
{
    if (![frame isKindOfClass:[YSVLCAudioFrame class]]) {
        [frame unlock];
        return nil;
    }
    if (![self->_context.inputDescriptor isEqualToDescriptor:frame.descriptor] ||
        ![self->_context.outputDescriptor isEqualToDescriptor:self->_descriptor]) {
        [self flush];
        YSVLCSWResample *context = [[YSVLCSWResample alloc] init];
        context.inputDescriptor = frame.descriptor;
        context.outputDescriptor = self->_descriptor;
        if ([context open]) {
            self->_context = context;
        }
    }
    if (!self->_context) {
        [frame unlock];
        return nil;
    }
    self->_track = frame.track;
    int nb_samples = [self->_context write:frame.data nb_samples:frame.numberOfSamples];
    YSVLCAudioFrame *ret = [self frameWithStart:frame.timeStamp nb_samples:nb_samples];
    self->_nextTimeStamp = CMTimeAdd(ret.timeStamp, ret.duration);
    [frame unlock];
    return ret;
}

- (YSVLCAudioFrame *)finish
{
    if (!self->_track || !self->_context || CMTIME_IS_INVALID(self->_nextTimeStamp)) {
        return nil;
    }
    int nb_samples = [self->_context write:NULL nb_samples:0];
    if (nb_samples <= 0) {
        return nil;
    }
    YSVLCAudioFrame *frame = [self frameWithStart:self->_nextTimeStamp nb_samples:nb_samples];
    return frame;
}

- (YSVLCAudioFrame *)frameWithStart:(CMTime)start nb_samples:(int)nb_samples
{
    YSVLCAudioFrame *frame = [YSVLCAudioFrame frameWithDescriptor:self->_descriptor numberOfSamples:nb_samples];
    uint8_t nb_planes = self->_descriptor.numberOfPlanes;
    uint8_t *data[YSVLCFramePlaneCount] = {NULL};
    for (int i = 0; i < nb_planes; i++) {
        data[i] = frame.core->data[i];
    }
    [self->_context read:data nb_samples:nb_samples];
    YSVLCCodecDescriptor *cd = [[YSVLCCodecDescriptor alloc] init];
    cd.track = self->_track;
    [frame setCodecDescriptor:cd];
    [frame fillWithTimeStamp:start decodeTimeStamp:start duration:CMTimeMake(nb_samples, self->_descriptor.sampleRate)];
    return frame;
}

- (void)flush
{
    self->_track = nil;
    self->_context = nil;
    self->_nextTimeStamp = kCMTimeInvalid;
}

@end
