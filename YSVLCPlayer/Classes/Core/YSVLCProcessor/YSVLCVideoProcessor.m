//
//  YSVLCVideoProcessor.m
//  YSVLCPlayer
//
//  Created by Single on 2019/8/13.
//  Copyright © 2019 single. All rights reserved.
//

#import "YSVLCVideoProcessor.h"
#import "YSVLCVideoFrame.h"

@interface YSVLCVideoProcessor ()

@property (nonatomic, strong, readonly) YSVLCTrackSelection *selection;

@end

@implementation YSVLCVideoProcessor

- (void)setSelection:(YSVLCTrackSelection *)selection action:(YSVLCTrackSelectionAction)action
{
    self->_selection = [selection copy];
}

- (__kindof YSVLCFrame *)putFrame:(__kindof YSVLCFrame *)frame
{
    if (![frame isKindOfClass:[YSVLCVideoFrame class]] ||
        ![self->_selection.tracks containsObject:frame.track]) {
        [frame unlock];
        return nil;
    }
    return frame;
}

- (__kindof YSVLCFrame *)finish
{
    return nil;
}

- (YSVLCCapacity)capacity
{
    return YSVLCCapacityCreate();
}

- (void)flush
{

}

- (void)close
{

}

@end
