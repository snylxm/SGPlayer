//
//  YSVLCObjectQueue.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/22.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCCapacity.h"
#import "YSVLCDefines.h"
#import "YSVLCData.h"

@interface YSVLCObjectQueue : NSObject

/**
 *
 */
- (instancetype)initWithMaxCount:(uint64_t)maxCount;

/**
 *
 */
@property (nonatomic) BOOL shouldSortObjects;

/**
 *
 */
- (YSVLCCapacity)capacity;

/**
 *
 */
- (BOOL)putObjectSync:(id<YSVLCData>)object;
- (BOOL)putObjectSync:(id<YSVLCData>)object before:(YSVLCBlock)before after:(YSVLCBlock)after;

/**
 *
 */
- (BOOL)putObjectAsync:(id<YSVLCData>)object;

/**
 *
 */
- (BOOL)getObjectSync:(id<YSVLCData> *)object;
- (BOOL)getObjectSync:(id<YSVLCData> *)object before:(YSVLCBlock)before after:(YSVLCBlock)after;

/**
 *
 */
- (BOOL)getObjectAsync:(id<YSVLCData> *)object;
- (BOOL)getObjectAsync:(id<YSVLCData> *)object timeReader:(YSVLCTimeReader)timeReader discarded:(uint64_t *)discarded;

/**
 *
 */
- (BOOL)flush;

/**
 *
 */
- (BOOL)destroy;

@end
