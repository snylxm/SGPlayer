//
//  YSVLCFrame+Internal.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/23.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCFrame.h"
#import "YSVLCAudioFrame.h"
#import "YSVLCVideoFrame.h"
#import "YSVLCCodecDescriptor.h"

@interface YSVLCFrame ()

/**
 *
 */
+ (instancetype)frame;

/**
 *
 */
@property (nonatomic, readonly) AVFrame *core;

/**
 *
 */
@property (nonatomic, strong) YSVLCCodecDescriptor *codecDescriptor;

/**
 *
 */
- (void)fill;

/**
 *
 */
- (void)fillWithFrame:(YSVLCFrame *)frame;

/**
 *
 */
- (void)fillWithTimeStamp:(CMTime)timeStamp decodeTimeStamp:(CMTime)decodeTimeStamp duration:(CMTime)duration;

@end

@interface YSVLCAudioFrame ()

/**
 *
 */
+ (instancetype)frameWithDescriptor:(YSVLCAudioDescriptor *)descriptor numberOfSamples:(int)numberOfSamples;

@end

@interface YSVLCVideoFrame ()

/**
 *
 */
+ (instancetype)frameWithDescriptor:(YSVLCVideoDescriptor *)descriptor;

@end
