//
//  YSVLCPaddingDemuxer.h
//  YSVLCPlayer
//
//  Created by Single on 2019/6/4.
//  Copyright © 2019 single. All rights reserved.
//

#import "YSVLCDemuxable.h"

@interface YSVLCPaddingDemuxer : NSObject <YSVLCDemuxable>

/**
 *
 */
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithDuration:(CMTime)duration;

@end
