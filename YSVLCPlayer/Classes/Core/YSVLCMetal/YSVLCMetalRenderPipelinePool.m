//
//  YSVLCMetalRenderPipelinePool.m
//  MetalTest
//
//  Created by Single on 2019/6/26.
//  Copyright © 2019 Single. All rights reserved.
//

#import "YSVLCMetalRenderPipelinePool.h"
#import "YSVLCMetalYUVRenderPipeline.h"
#import "YSVLCMetalNV12RenderPipeline.h"
#import "YSVLCMetalBGRARenderPipeline.h"

#import "YSVLCPLFTargets.h"
#if YSVLCPLATFORM_TARGET_OS_IPHONE
#import "YSVLCMetalShader_iOS.h"
#elif YSVLCPLATFORM_TARGET_OS_TV
#import "YSVLCMetalShader_tvOS.h"
#elif YSVLCPLATFORM_TARGET_OS_MAC
#import "YSVLCMetalShader_macOS.h"
#endif

@interface YSVLCMetalRenderPipelinePool ()

@property (nonatomic, strong) id<MTLDevice> device;
@property (nonatomic, strong) id<MTLLibrary> library;
@property (nonatomic, strong) YSVLCMetalRenderPipeline *yuv;
@property (nonatomic, strong) YSVLCMetalRenderPipeline *nv12;
@property (nonatomic, strong) YSVLCMetalRenderPipeline *bgra;

@end

@implementation YSVLCMetalRenderPipelinePool

- (instancetype)initWithDevice:(id<MTLDevice>)device
{
    if (self = [super init]) {
        self.device = device;
        self.library = [device newLibraryWithData:dispatch_data_create(metallib, sizeof(metallib), dispatch_get_global_queue(0, 0), ^{}) error:NULL];
    }
    return self;
}

- (YSVLCMetalRenderPipeline *)pipelineWithCVPixelFormat:(OSType)pixpelFormat
{
    if (pixpelFormat == kCVPixelFormatType_420YpCbCr8Planar) {
        return self.yuv;
    } else if (pixpelFormat == kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange) {
        return self.nv12;
    } else if (pixpelFormat == kCVPixelFormatType_32BGRA) {
        return self.bgra;
    }
    return nil;
}

- (YSVLCMetalRenderPipeline *)pipelineWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer
{
    return [self pipelineWithCVPixelFormat:CVPixelBufferGetPixelFormatType(pixelBuffer)];
}

- (YSVLCMetalRenderPipeline *)yuv
{
    if (_yuv == nil) {
        _yuv = [[YSVLCMetalYUVRenderPipeline alloc] initWithDevice:self.device library:self.library];
    }
    return _yuv;
}

- (YSVLCMetalRenderPipeline *)nv12
{
    if (_nv12 == nil) {
        _nv12 = [[YSVLCMetalNV12RenderPipeline alloc] initWithDevice:self.device library:self.library];
    }
    return _nv12;
}

- (YSVLCMetalRenderPipeline *)bgra
{
    if (_bgra == nil) {
        _bgra = [[YSVLCMetalBGRARenderPipeline alloc] initWithDevice:self.device library:self.library];
    }
    return _bgra;
}

@end
