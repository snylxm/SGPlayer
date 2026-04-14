//
//  YSVLCPlayerItem.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/16.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCTrackSelection.h"
#import "YSVLCAsset.h"
#import "YSVLCTrack.h"

@interface YSVLCPlayerItem : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/*!
 @method initWithAsset:
 @abstract
    Initializes an YSVLCPlayerItem with asset.
 */
- (instancetype)initWithAsset:(YSVLCAsset *)asset;

/*!
 @property error
 @abstract
    If the loading item failed, this describes the error that caused the failure.
 */
@property (nonatomic, copy, readonly) NSError *error;

/*!
 @property tracks
 @abstract
    Provides array of YSVLCPlayerItem tracks.
 */
@property (nonatomic, copy, readonly) NSArray<YSVLCTrack *> *tracks;

/*!
 @property duration
 @abstract
    Indicates the metadata of the item.
 */
@property (nonatomic, copy, readonly) NSDictionary *metadata;

/*!
 @property duration
 @abstract
    Indicates the duration of the item.
 */
@property (nonatomic, readonly) CMTime duration;

/*!
 @property duration
 @abstract
    Indicates the audioSelection of the item.
 */
@property (nonatomic, copy, readonly) YSVLCTrackSelection *audioSelection;

/*!
 @method setAudioSelection:action:
 @abstract
    Select specific audio tracks.
 */
- (void)setAudioSelection:(YSVLCTrackSelection *)audioSelection action:(YSVLCTrackSelectionAction)action;

/*!
 @property duration
 @abstract
    Indicates the videoSelection of the item.
 */
@property (nonatomic, copy, readonly) YSVLCTrackSelection *videoSelection;

/*!
 @method setVideoSelection:action:
 @abstract
    Select specific video tracks.
 */
- (void)setVideoSelection:(YSVLCTrackSelection *)videoSelection action:(YSVLCTrackSelectionAction)action;

@end
