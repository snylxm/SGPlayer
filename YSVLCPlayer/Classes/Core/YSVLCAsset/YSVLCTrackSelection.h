//
//  YSVLCTrackSelection.h
//  YSVLCPlayer
//
//  Created by Single on 2019/8/13.
//  Copyright © 2019 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCTrack.h"

typedef NS_OPTIONS(NSUInteger, YSVLCTrackSelectionAction) {
    YSVLCTrackSelectionActionTracks  = 1 << 0,
    YSVLCTrackSelectionActionWeights = 1 << 1,
};

@interface YSVLCTrackSelection : NSObject <NSCopying>

/*!
 @property tracks
 @abstract
    Provides array of YSVLCTrackSelection tracks.
 */
@property (nonatomic, copy) NSArray<YSVLCTrack *> *tracks;

/*!
 @property weights
 @abstract
    Provides array of YSVLCTrackSelection weights.
 */
@property (nonatomic, copy) NSArray<NSNumber *> *weights;

@end
