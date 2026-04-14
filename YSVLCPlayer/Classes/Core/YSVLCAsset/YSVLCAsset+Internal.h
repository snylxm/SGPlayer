//
//  YSVLCAsset+Internal.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/9/25.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCAsset.h"
#import "YSVLCDemuxable.h"

@interface YSVLCAsset ()

/*!
 @method newDemuxer
 @abstract
    Create a new demuxer.
 */
- (id<YSVLCDemuxable>)newDemuxer;

@end
