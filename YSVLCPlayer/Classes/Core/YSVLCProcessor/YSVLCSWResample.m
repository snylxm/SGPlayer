//
//  YSVLCSWResample.m
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/30.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCSWResample.h"
#import "YSVLCDescriptor+Internal.h"
#import "YSVLCFFmpeg.h"
#import "YSVLCFrame.h"

@interface YSVLCSWResample ()

{
    AVBufferRef *_buffer[YSVLCFramePlaneCount];
}

@property (nonatomic, readonly) SwrContext *context;

@end

@implementation YSVLCSWResample

- (void)dealloc
{
    if (self->_context) {
        swr_free(&_context);
        self->_context = nil;
    }
    for (int i = 0; i < YSVLCFramePlaneCount; i++) {
        av_buffer_unref(&self->_buffer[i]);
        self->_buffer[i] = nil;
    }
}

- (BOOL)open
{
    if (!self->_inputDescriptor ||
        !self->_outputDescriptor) {
        return NO;
    }
    AVChannelLayout inputChannelLayout = self->_inputDescriptor.channelLayout;
    AVChannelLayout outputChannelLayout = self->_outputDescriptor.channelLayout;
    int result = swr_alloc_set_opts2(&self->_context,
                                     &outputChannelLayout,
                                     self->_outputDescriptor.format,
                                     self->_outputDescriptor.sampleRate,
                                     &inputChannelLayout,
                                     self->_inputDescriptor.format,
                                     self->_inputDescriptor.sampleRate,
                                     0, NULL);
    if (result < 0) {
        return NO;
    }
    if (swr_init(self->_context) < 0) {
        return NO;
    }
    return YES;
}

- (int)write:(uint8_t **)data nb_samples:(int)nb_samples
{
    int numberOfPlanes = self->_outputDescriptor.numberOfPlanes;
    int numberOfSamples = swr_get_out_samples(self->_context, nb_samples);
    int linesize = [self->_outputDescriptor linesize:numberOfSamples];
    uint8_t *o_data[YSVLCFramePlaneCount] = {NULL};
    for (int i = 0; i < numberOfPlanes; i++) {
        if (!self->_buffer[i] || self->_buffer[i]->size < linesize) {
            av_buffer_realloc(&self->_buffer[i], linesize);
        }
        o_data[i] = self->_buffer[i]->data;
    }
    return swr_convert(self->_context,
                       (uint8_t **)o_data,
                       numberOfSamples,
                       (const uint8_t **)data,
                       nb_samples);
}

- (int)read:(uint8_t **)data nb_samples:(int)nb_samples
{
    int numberOfPlanes = self->_outputDescriptor.numberOfPlanes;
    int linesize = [self->_outputDescriptor linesize:nb_samples];
    for (int i = 0; i < numberOfPlanes; i++) {
        memcpy(data[i], self->_buffer[i]->data, linesize);
    }
    return nb_samples;
}

- (int)delay
{
    int64_t delay = swr_get_delay(self->_context, self->_outputDescriptor.sampleRate);
    NSAssert(delay < INT32_MAX, @"Invalid ");
    return (int)delay;
}

@end
