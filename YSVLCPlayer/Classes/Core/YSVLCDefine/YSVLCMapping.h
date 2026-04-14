//
//  YSVLCMapping.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/26.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCVideoRenderer.h"
#import "YSVLCMetalViewport.h"
#import "YSVLCFFmpeg.h"

// YSVLC <-> YSVLCMetal
YSVLCMetalViewportMode YSVLCScaling2Viewport(YSVLCScalingMode mode);
YSVLCScalingMode YSVLCViewport2Scaling(YSVLCMetalViewportMode mode);

// FF <-> YSVLC
YSVLCMediaType YSVLCMediaTypeFF2YSVLC(enum AVMediaType mediaType);
enum AVMediaType YSVLCMediaTypeYSVLC2FF(YSVLCMediaType mediaType);

// FF <-> AV
OSType YSVLCPixelFormatFF2AV(enum AVPixelFormat format);
enum AVPixelFormat YSVLCPixelFormatAV2FF(OSType format);

// FF <-> NS
AVDictionary * YSVLCDictionaryNS2FF(NSDictionary *dictionary);
NSDictionary * YSVLCDictionaryFF2NS(AVDictionary *dictionary);
