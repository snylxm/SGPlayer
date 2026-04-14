//
//  YSVLCObjectPool.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/22.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCData.h"

@interface YSVLCObjectPool : NSObject

+ (instancetype)sharedPool;

/**
 *
 */
- (__kindof id<YSVLCData>)objectWithClass:(Class)class reuseName:(NSString *)reuseName;

/**
 *
 */
- (void)comeback:(id<YSVLCData>)object;

/**
 *
 */
- (void)flush;

@end
