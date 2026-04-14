//
//  YSVLCMutableAsset.m
//  YSVLCPlayer
//
//  Created by Single on 2018/11/14.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCMutableAsset.h"
#import "YSVLCAsset+Internal.h"
#import "YSVLCTrack+Internal.h"
#import "YSVLCTrackDemuxer.h"
#import "YSVLCMutilDemuxer.h"

@interface YSVLCMutableAsset ()

{
    NSMutableArray<YSVLCMutableTrack *> *_tracks;
}

@end

@implementation YSVLCMutableAsset

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCMutableAsset *obj = [super copyWithZone:zone];
    obj->_tracks = [self->_tracks mutableCopy];
    return obj;
}

- (instancetype)init
{
    if (self = [super init]) {
        self->_tracks = [NSMutableArray array];
    }
    return self;
}

- (NSArray<YSVLCMutableTrack *> *)tracks
{
    return [self->_tracks copy];
}

- (YSVLCMutableTrack *)addTrack:(YSVLCMediaType)type
{
    NSInteger index = self->_tracks.count;
    YSVLCMutableTrack *obj = [[YSVLCMutableTrack alloc] initWithType:type index:index];
    [self->_tracks addObject:obj];
    return obj;
}

- (id<YSVLCDemuxable>)newDemuxer
{
    NSMutableArray *demuxables = [NSMutableArray array];
    for (YSVLCMutableTrack *obj in self->_tracks) {
        YSVLCTrackDemuxer *demuxer = [[YSVLCTrackDemuxer alloc] initWithTrack:obj];
        [demuxables addObject:demuxer];
    }
    return [[YSVLCMutilDemuxer alloc] initWithDemuxables:demuxables];
}

@end
