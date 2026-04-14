//
//  YSVLCTrackDemuxer.h
//  YSVLCPlayer
//
//  Created by Single on 2018/11/14.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCDemuxable.h"
#import "YSVLCMutableTrack.h"

@interface YSVLCTrackDemuxer : NSObject <YSVLCDemuxable>

/**
 *
 */
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithTrack:(YSVLCMutableTrack *)track;

@end
