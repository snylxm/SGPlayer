//
//  YSVLCAudioMixer.h
//  YSVLCPlayer
//
//  Created by Single on 2018/11/29.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCAudioDescriptor.h"
#import "YSVLCAudioFrame.h"
#import "YSVLCCapacity.h"

@interface YSVLCAudioMixer : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/**
 *
 */
- (instancetype)initWithTracks:(NSArray<YSVLCTrack *> *)tracks weights:(NSArray<NSNumber *> *)weights;

/**
 *
 */
@property (nonatomic, copy, readonly) NSArray<YSVLCTrack *> *tracks;

/**
 *
 */
@property (nonatomic, copy) NSArray<NSNumber *> *weights;

/**
 *
 */
- (YSVLCAudioFrame *)putFrame:(YSVLCAudioFrame *)frame;

/**
 *
 */
- (YSVLCAudioFrame *)finish;

/**
 *
 */
- (YSVLCCapacity)capacity;

/**
 *
 */
- (void)flush;

@end
