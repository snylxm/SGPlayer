//
//  YSVLCVideoFrame.m
//  YSVLCPlayer
//
//  Created by Single on 2018/1/22.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCVideoFrame.h"
#import "YSVLCFrame+Internal.h"
#import "YSVLCDescriptor+Internal.h"
#import "YSVLCObjectPool.h"
#import "YSVLCMapping.h"
#import "YSVLCSWScale.h"

@interface YSVLCVideoFrame ()

{
    CVPixelBufferRef _pixelBuffer;
    int _linesize[YSVLCFramePlaneCount];
    uint8_t *_data[YSVLCFramePlaneCount];
}

@end

@implementation YSVLCVideoFrame

+ (instancetype)frame
{
    static NSString *name = @"YSVLCVideoFrame";
    return [[YSVLCObjectPool sharedPool] objectWithClass:[self class] reuseName:name];
}

+ (instancetype)frameWithDescriptor:(YSVLCVideoDescriptor *)descriptor
{
    YSVLCVideoFrame *frame = [YSVLCVideoFrame frame];
    uint8_t *data[YSVLCFramePlaneCount] = {nil};
    int linesize[YSVLCFramePlaneCount] = {0};
    int result = av_image_alloc(data,
                                linesize,
                                descriptor.width,
                                descriptor.height,
                                descriptor.format,
                                1);
    if (result < 0) {
        return frame;
    }
    frame.core->width = descriptor.width;
    frame.core->height = descriptor.height;
    frame.core->format = descriptor.format;
    frame.core->sample_aspect_ratio = (AVRational){
        descriptor.sampleAspectRatio.num,
        descriptor.sampleAspectRatio.den
    };
    for (int i = 0; i < descriptor.numberOfPlanes; i++) {
        AVBufferRef *buffer = av_buffer_create(data[i], linesize[i], NULL, NULL, 0);
        frame.core->buf[i] = buffer;
        frame.core->data[i] = buffer->data;
        frame.core->linesize[i] = buffer->size;
    }
    return frame;
}

#pragma mark - Setter & Getter

- (YSVLCMediaType)type
{
    return YSVLCMediaTypeVideo;
}

- (int *)linesize
{
    return self->_linesize;
}

- (uint8_t **)data
{
    return self->_data;
}

- (CVPixelBufferRef)pixelBuffer
{
    return self->_pixelBuffer;
}

- (YSVLCPLFImage *)image
{
    YSVLCRational presentationSize = self->_descriptor.presentationSize;
    if (presentationSize.num == 0 ||
        presentationSize.den == 0) {
        return nil;
    }
    YSVLCVideoDescriptor *descriptor = [[YSVLCVideoDescriptor alloc] init];
    descriptor.format = AV_PIX_FMT_RGB24;
    descriptor.width = presentationSize.num;
    descriptor.height = presentationSize.den;
    const uint8_t *src_data[YSVLCFramePlaneCount] = {nil};
    uint8_t *dst_data[YSVLCFramePlaneCount] = {nil};
    int src_linesize[YSVLCFramePlaneCount] = {0};
    int dst_linesize[YSVLCFramePlaneCount] = {0};
    if (self->_pixelBuffer) {
        CVReturn error = CVPixelBufferLockBaseAddress(self->_pixelBuffer, kCVPixelBufferLock_ReadOnly);
        if (error != kCVReturnSuccess) {
            return nil;
        }
        if (CVPixelBufferIsPlanar(self->_pixelBuffer)) {
            int planes = (int)CVPixelBufferGetPlaneCount(self->_pixelBuffer);
            for (int i = 0; i < planes; i++) {
                src_data[i] = CVPixelBufferGetBaseAddressOfPlane(self->_pixelBuffer, i);
                src_linesize[i] = (int)CVPixelBufferGetBytesPerRowOfPlane(self->_pixelBuffer, i);
            }
        } else {
            src_data[0] = CVPixelBufferGetBaseAddress(self->_pixelBuffer);
            src_linesize[0] = (int)CVPixelBufferGetBytesPerRow(self->_pixelBuffer);
        }
        CVPixelBufferUnlockBaseAddress(self->_pixelBuffer, kCVPixelBufferLock_ReadOnly);
    } else {
        for (int i = 0; i < YSVLCFramePlaneCount; i++) {
            AVFrame *frame = self.core;
            src_data[i] = frame->data[i];
            src_linesize[i] = frame->linesize[i];
        }
    }
    if (!src_data[0] ||
        !src_linesize[0]) {
        return nil;
    }
    YSVLCSWScale *context = [[YSVLCSWScale alloc] init];
    context.inputDescriptor = self->_descriptor;
    context.outputDescriptor = descriptor;
    if (![context open]) {
        return nil;
    }
    int result = av_image_alloc(dst_data,
                                (int *)dst_linesize,
                                descriptor.width,
                                descriptor.height,
                                descriptor.format,
                                1);
    if (result < 0) {
        return nil;
    }
    result = [context convert:src_data
                inputLinesize:src_linesize
                   outputData:dst_data
               outputLinesize:dst_linesize];
    if (result < 0) {
        av_freep(dst_data);
        return nil;
    }
    YSVLCPLFImage *image = YSVLCPLFImageWithRGBData(dst_data[0],
                                              dst_linesize[0],
                                              descriptor.width,
                                              descriptor.height);
    av_freep(dst_data);
    return image;
}

#pragma mark - Data

- (void)clear
{
    [super clear];
    for (int i = 0; i < YSVLCFramePlaneCount; i++) {
        self->_data[i] = nil;
        self->_linesize[i] = 0;
    }
    self->_pixelBuffer = nil;
    self->_descriptor = nil;
}

#pragma mark - Control

- (void)fill
{
    [super fill];
    [self fillData];
}

- (void)fillWithFrame:(YSVLCFrame *)frame
{
    [super fillWithFrame:frame];
    YSVLCVideoFrame *videoFrame = (YSVLCVideoFrame *)frame;
    self->_pixelBuffer = videoFrame->_pixelBuffer;
    self->_descriptor = videoFrame->_descriptor.copy;
    for (int i = 0; i < YSVLCFramePlaneCount; i++) {
        self->_data[i] = videoFrame->_data[i];
        self->_linesize[i] = videoFrame->_linesize[i];
    }
}

- (void)fillWithTimeStamp:(CMTime)timeStamp decodeTimeStamp:(CMTime)decodeTimeStamp duration:(CMTime)duration
{
    [super fillWithTimeStamp:timeStamp decodeTimeStamp:decodeTimeStamp duration:duration];
    [self fillData];
}

- (void)fillData
{
    AVFrame *frame = self.core;
    self->_descriptor = [[YSVLCVideoDescriptor alloc] initWithFrame:frame];
    if (frame->format == AV_PIX_FMT_VIDEOTOOLBOX) {
        self->_pixelBuffer = (CVPixelBufferRef)(frame->data[3]);
        self->_descriptor.cv_format = CVPixelBufferGetPixelFormatType(self->_pixelBuffer);
    }
    for (int i = 0; i < YSVLCFramePlaneCount; i++) {
        self->_data[i] = frame->data[i];
        self->_linesize[i] = frame->linesize[i];
    }
}

@end
