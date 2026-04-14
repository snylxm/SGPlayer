//
//  YSVLCCodecContext.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/8/16.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCCodecDescriptor.h"
#import "YSVLCDecoderOptions.h"
#import "YSVLCPacket.h"
#import "YSVLCFrame.h"

@interface YSVLCCodecContext : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithTimebase:(AVRational)timebase
                        codecpar:(AVCodecParameters *)codecpar
                  frameGenerator:(__kindof YSVLCFrame *(^)(void))frameGenerator;

/**
 *
 */
@property (nonatomic, strong) YSVLCDecoderOptions *options;

/**
 *
 */
- (BOOL)open;

/**
 *
 */
- (void)close;

/**
 *
 */
- (void)flush;

/**
 *
 */
- (NSArray<__kindof YSVLCFrame *> *)decode:(YSVLCPacket *)packet;

@end
