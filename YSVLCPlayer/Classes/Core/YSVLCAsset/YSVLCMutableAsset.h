//
//  YSVLCMutableAsset.h
//  YSVLCPlayer
//
//  Created by Single on 2018/11/14.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCAsset.h"
#import "YSVLCDefines.h"
#import "YSVLCMutableTrack.h"

@interface YSVLCMutableAsset : YSVLCAsset

/*!
 @property tracks
 @abstract
    Provides array of mutable asset tracks.
*/
@property (nonatomic, copy, readonly) NSArray<YSVLCMutableTrack *> *tracks;

/*!
 @method addTrack:
 @abstract
    Add a track to the asset.
 
 @discussion
    Returns a initialized mutable track of the given type.
 */
- (YSVLCMutableTrack *)addTrack:(YSVLCMediaType)type;

@end
