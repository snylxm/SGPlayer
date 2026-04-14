//
//  YSVLCPaddingSegment.h
//  YSVLCPlayer
//
//  Created by Single on 2019/9/19.
//  Copyright © 2019 single. All rights reserved.
//

#import "YSVLCSegment.h"

@interface YSVLCPaddingSegment : YSVLCSegment

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithDuration:(CMTime)duration;

/**
 *
 */
@property (nonatomic, readonly) CMTime duration;

@end
