//
//  YSVLCURLDemuxer.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/8/13.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCDemuxable.h"

@interface YSVLCURLDemuxer : NSObject <YSVLCDemuxable>

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/*!
 @method initWithURL:
 @abstract
    Initializes an YSVLCURLDemuxer with an NSURL.
 */
- (instancetype)initWithURL:(NSURL *)URL;

/*!
 @property URL
 @abstract
    Indicates the URL of the demuxer.
 */
@property (nonatomic, copy, readonly) NSURL *URL;

@end
