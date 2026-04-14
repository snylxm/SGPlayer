//
//  YSVLCSegment+Internal.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/9/25.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCSegment.h"
#import "YSVLCDemuxable.h"

@interface YSVLCSegment ()

/**
 *
 */
- (NSString *)sharedDemuxerKey;

/**
 *
 */
- (id<YSVLCDemuxable>)newDemuxer;

/**
 *
 */
- (id<YSVLCDemuxable>)newDemuxerWithSharedDemuxer:(id<YSVLCDemuxable>)demuxer;

@end
