//
//  YSVLCMetalViewport.h
//  YSVLCPlayer
//
//  Created by Single on 2019/6/27.
//  Copyright © 2019 single. All rights reserved.
//

#import <Metal/Metal.h>

typedef NS_ENUM(NSUInteger, YSVLCMetalViewportMode) {
    YSVLCMetalViewportModeResize           = 0,
    YSVLCMetalViewportModeResizeAspect     = 1,
    YSVLCMetalViewportModeResizeAspectFill = 2,
};

@interface YSVLCMetalViewport : NSObject

+ (MTLViewport)viewportWithLayerSize:(MTLSize)layerSize;
+ (MTLViewport)viewportWithLayerSizeForLeft:(MTLSize)layerSize;
+ (MTLViewport)viewportWithLayerSizeForRight:(MTLSize)layerSize;
+ (MTLViewport)viewportWithLayerSize:(MTLSize)layerSize textureSize:(MTLSize)textureSize mode:(YSVLCMetalViewportMode)mode;


@end
