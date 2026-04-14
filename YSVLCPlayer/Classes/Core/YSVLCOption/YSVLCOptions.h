//
//  YSVLCOptions.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/29.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCProcessorOptions.h"
#import "YSVLCDecoderOptions.h"
#import "YSVLCDemuxerOptions.h"

@interface YSVLCOptions : NSObject <NSCopying>

/*!
 @method sharedOptions
 @abstract
    Globally shared configuration options.
 */
+ (instancetype)sharedOptions;

/*!
 @property demuxer
 @abstract
    The options for demuxer.
 */
@property (nonatomic, strong) YSVLCDemuxerOptions *demuxer;

/*!
 @property decoder
 @abstract
    The options for decoder.
 */
@property (nonatomic, strong) YSVLCDecoderOptions *decoder;

/*!
 @property processor
 @abstract
    The options for processor.
 */
@property (nonatomic, strong) YSVLCProcessorOptions *processor;

@end
