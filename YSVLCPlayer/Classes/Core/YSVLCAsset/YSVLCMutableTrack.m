//
//  YSVLCMutableTrack.m
//  YSVLCPlayer
//
//  Created by Single on 2018/11/29.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCMutableTrack.h"
#import "YSVLCTrack+Internal.h"

@interface YSVLCMutableTrack ()

{
    NSMutableArray<YSVLCSegment *> *_segments;
}

@end

@implementation YSVLCMutableTrack

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCMutableTrack *obj = [super copyWithZone:zone];
    obj->_segments = [self->_segments mutableCopy];
    obj->_subTracks = [self->_subTracks copy];
    return obj;
}

- (instancetype)initWithType:(YSVLCMediaType)type index:(NSInteger)index
{
    if (self = [super initWithType:type index:index]) {
        self->_segments = [NSMutableArray array];
    }
    return self;
}

- (void *)coreptr
{
    return [self core];
}

- (AVStream *)core
{
    void *ret = [super core];
    if (ret) {
        return ret;
    }
    for (YSVLCTrack *obj in self->_subTracks) {
        if (obj.core) {
            ret = obj.core;
            break;
        }
    }
    return ret;
}

- (BOOL)appendSegment:(YSVLCSegment *)segment
{
    [self->_segments addObject:segment];
    return YES;
}

@end
