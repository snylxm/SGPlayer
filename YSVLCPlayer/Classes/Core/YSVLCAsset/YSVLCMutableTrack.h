//
//  YSVLCMutableTrack.h
//  YSVLCPlayer
//
//  Created by Single on 2018/11/29.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCSegment.h"
#import "YSVLCTrack.h"

@interface YSVLCMutableTrack : YSVLCTrack

/*!
 @property subTracks
 @abstract
    Indicates the sub tracks.
 */
@property (nonatomic, copy, readonly) NSArray<YSVLCTrack *> *subTracks;

/*!
 @property segments
 @abstract
    Provides array of YSVLCMutableTrack segments.
 */
@property (nonatomic, copy, readonly) NSArray<YSVLCSegment *> *segments;

/*!
 @method appendSegment:
 @abstract
    Append a segment to the track.
 */
- (BOOL)appendSegment:(YSVLCSegment *)segment;

@end
