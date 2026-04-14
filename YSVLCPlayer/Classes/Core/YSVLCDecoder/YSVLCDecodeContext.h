//
//  YSVLCDecodeContext.h
//  KTVMediaKitDemo
//
//  Created by Single on 2019/11/18.
//  Copyright © 2019 Single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCDecoderOptions.h"
#import "YSVLCCapacity.h"
#import "YSVLCPacket.h"
#import "YSVLCFrame.h"

@interface YSVLCDecodeContext : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithDecoderClass:(Class)decoderClass;

/**
 *
 */
@property (nonatomic, copy) YSVLCDecoderOptions *options;

/**
 *
 */
@property (nonatomic, readonly) CMTime decodeTimeStamp;

/**
 *
 */
- (YSVLCCapacity)capacity;

/**
 *
 */
- (void)putPacket:(YSVLCPacket *)packet;

/**
 *
 */
- (BOOL)needsPredecode;

/**
 *
 */
- (void)predecode:(YSVLCBlock)lock unlock:(YSVLCBlock)unlock;

/**
 *
 */
- (NSArray<__kindof YSVLCFrame *> *)decode:(YSVLCBlock)lock unlock:(YSVLCBlock)unlock;

/**
 *
 */
- (void)setNeedsFlush;

/**
 *
 */
- (void)markAsFinished;

/**
 *
 */
- (void)destory;

@end

