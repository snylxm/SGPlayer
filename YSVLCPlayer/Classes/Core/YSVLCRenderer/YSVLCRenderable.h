//
//  YSVLCRenderable.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/19.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCCapacity.h"
#import "YSVLCFrame.h"

@protocol YSVLCRenderableDelegate;

/**
 *
 */
typedef NS_ENUM(NSUInteger, YSVLCRenderableState) {
    YSVLCRenderableStateNone      = 0,
    YSVLCRenderableStateRendering = 1,
    YSVLCRenderableStatePaused    = 2,
    YSVLCRenderableStateFinished  = 3,
    YSVLCRenderableStateFailed    = 4,
};

@protocol YSVLCRenderable <NSObject>

/**
 *
 */
@property (nonatomic, weak) id<YSVLCRenderableDelegate> delegate;

/**
 *
 */
@property (nonatomic, readonly) YSVLCRenderableState state;

/**
 *
 */
- (YSVLCCapacity)capacity;

/**
 *
 */
- (BOOL)open;

/**
 *
 */
- (BOOL)close;

/**
 *
 */
- (BOOL)pause;

/**
 *
 */
- (BOOL)resume;

/**
 *
 */
- (BOOL)flush;

/**
 *
 */
- (BOOL)finish;

@end

@protocol YSVLCRenderableDelegate <NSObject>

/**
 *
 */
- (void)renderable:(id<YSVLCRenderable>)renderable didChangeState:(YSVLCRenderableState)state;

/**
 *
 */
- (void)renderable:(id<YSVLCRenderable>)renderable didChangeCapacity:(YSVLCCapacity)capacity;

/**
 *
 */
- (__kindof YSVLCFrame *)renderable:(id<YSVLCRenderable>)renderable fetchFrame:(YSVLCTimeReader)timeReader;

@end
