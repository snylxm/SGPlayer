//
//  YSVLCTrack+Internal.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/23.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCTrack.h"
#import "YSVLCFFmpeg.h"
#import "YSVLCMutableTrack.h"

@interface YSVLCTrack ()

/*!
 @method initWithType:index:
 @abstract
    Initializes an YSVLCTrack.
 */
- (instancetype)initWithType:(YSVLCMediaType)type index:(NSInteger)index;

/*!
 @property core
 @abstract
    Indicates the pointer to the AVStream.
*/
@property (nonatomic) AVStream *core;

@end

@interface YSVLCMutableTrack ()

/*!
 @property subTracks
 @abstract
    Indicates the sub tracks.
 */
@property (nonatomic, copy) NSArray<YSVLCTrack *> *subTracks;

@end
