//
//  YSVLCMetalRenderer.h
//  MetalTest
//
//  Created by Single on 2019/6/24.
//  Copyright © 2019 Single. All rights reserved.
//

#import <simd/simd.h>
#import <Metal/Metal.h>
#import "YSVLCMetalModel.h"
#import "YSVLCMetalProjection.h"
#import "YSVLCMetalRenderPipeline.h"

@interface YSVLCMetalRenderer : NSObject

- (instancetype)initWithDevice:(id<MTLDevice>)device;

- (id<MTLCommandBuffer>)drawModel:(YSVLCMetalModel *)model
                        viewports:(MTLViewport[])viewports
                         pipeline:(YSVLCMetalRenderPipeline *)pipeline
                      projections:(NSArray<YSVLCMetalProjection *> *)projections
                    inputTextures:(NSArray<id<MTLTexture>> *)inputTextures
                    outputTexture:(id<MTLTexture>)outputTexture;

@end
