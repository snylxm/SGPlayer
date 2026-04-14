//
//  YSVLCMetalRenderPipelinePool.h
//  MetalTest
//
//  Created by Single on 2019/6/26.
//  Copyright © 2019 Single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCMetalRenderPipeline.h"
#import <CoreVideo/CoreVideo.h>

@interface YSVLCMetalRenderPipelinePool : NSObject

- (instancetype)initWithDevice:(id<MTLDevice>)device;

- (YSVLCMetalRenderPipeline *)pipelineWithCVPixelFormat:(OSType)pixpelFormat;
- (YSVLCMetalRenderPipeline *)pipelineWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer;

@end
