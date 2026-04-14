//
//  YSVLCProcessor.h
//  YSVLCPlayer
//
//  Created by Single on 2019/8/13.
//  Copyright © 2019 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCTrackSelection.h"
#import "YSVLCCapacity.h"
#import "YSVLCFrame.h"

@protocol YSVLCProcessor <NSObject>

/**
 *
 */
- (void)setSelection:(YSVLCTrackSelection *)selection action:(YSVLCTrackSelectionAction)action;

/**
 *
 */
- (__kindof YSVLCFrame *)putFrame:(__kindof YSVLCFrame *)frame;

/**
 *
 */
- (__kindof YSVLCFrame *)finish;

/**
 *
 */
- (YSVLCCapacity)capacity;

/**
 *
 */
- (void)flush;

/**
 *
 */
- (void)close;

@end
