//
//  YSVLCAudioProcessor.m
//  YSVLCPlayer
//
//  Created by Single on 2018/11/28.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCAudioProcessor.h"
#import "YSVLCAudioMixer.h"

@interface YSVLCAudioProcessor ()

@property (nonatomic, strong, readonly) YSVLCAudioMixer *mixer;
@property (nonatomic, strong, readonly) YSVLCTrackSelection *selection;

@end

@implementation YSVLCAudioProcessor

- (void)setSelection:(YSVLCTrackSelection *)selection action:(YSVLCTrackSelectionAction)action
{
    self->_selection = [selection copy];
    if (action & YSVLCTrackSelectionActionTracks) {
        self->_mixer = [[YSVLCAudioMixer alloc] initWithTracks:selection.tracks weights:selection.weights];
    } else if (action & YSVLCTrackSelectionActionWeights) {
        self->_mixer.weights = selection.weights;
    }
}

- (__kindof YSVLCFrame *)putFrame:(__kindof YSVLCFrame *)frame
{
    if (![frame isKindOfClass:[YSVLCAudioFrame class]] ||
        ![self->_selection.tracks containsObject:frame.track]) {
        [frame unlock];
        return nil;
    }
    return [self->_mixer putFrame:frame];
}

- (YSVLCAudioFrame *)finish
{
    return [self->_mixer finish];
}

- (YSVLCCapacity)capacity
{
    return [self->_mixer capacity];
}

- (void)flush
{
    [self->_mixer flush];
}

- (void)close
{
    self->_mixer = nil;
}

@end
