//
//  YSVLCTrack.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/17.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCDefines.h"

@interface YSVLCTrack : NSObject <NSCopying>

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/*!
 @property coreptr
 @abstract
    Indicates the pointer to the AVStream.
 */
@property (nonatomic, readonly) void *coreptr;

/*!
 @property type
 @abstract
    Indicates the track media type.
 */
@property (nonatomic, readonly) YSVLCMediaType type;

/*!
 @property type
 @abstract
    Indicates the track index.
 */
@property (nonatomic, readonly) NSInteger index;

/*!
 @method trackWithTracks:type:
 @abstract
   Get track with media type.
*/
+ (YSVLCTrack *)trackWithTracks:(NSArray<YSVLCTrack *> *)tracks type:(YSVLCMediaType)type;

/*!
 @method trackWithTracks:index:
 @abstract
   Get track with index.
*/
+ (YSVLCTrack *)trackWithTracks:(NSArray<YSVLCTrack *> *)tracks index:(NSInteger)index;

/*!
 @method tracksWithTracks:type:
 @abstract
   Get tracks with media types.
*/
+ (NSArray<YSVLCTrack *> *)tracksWithTracks:(NSArray<YSVLCTrack *> *)tracks type:(YSVLCMediaType)type;

@end
