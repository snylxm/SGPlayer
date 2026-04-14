//
//  YSVLCTrackSelection.m
//  YSVLCPlayer
//
//  Created by Single on 2019/8/13.
//  Copyright © 2019 single. All rights reserved.
//

#import "YSVLCTrackSelection.h"

@implementation YSVLCTrackSelection

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCTrackSelection *obj = [[YSVLCTrackSelection alloc] init];
    obj->_tracks = self->_tracks;
    obj->_weights = self->_weights;
    return obj;
}

@end
