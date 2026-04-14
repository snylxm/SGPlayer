//
//  YSVLCTrack.m
//  YSVLCPlayer
//
//  Created by Single on 2018/1/17.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCTrack.h"
#import "YSVLCTrack+Internal.h"

@implementation YSVLCTrack

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCTrack *obj = [[self.class alloc] init];
    obj->_type = self->_type;
    obj->_index = self->_index;
    obj->_core = self->_core;
    return obj;
}

- (instancetype)initWithType:(YSVLCMediaType)type index:(NSInteger)index
{
    if (self = [super init]) {
        self->_type = type;
        self->_index = index;
    }
    return self;
}

- (void *)coreptr
{
    return self->_core;
}

+ (YSVLCTrack *)trackWithTracks:(NSArray<YSVLCTrack *> *)tracks type:(YSVLCMediaType)type
{
    for (YSVLCTrack *obj in tracks) {
        if (obj.type == type) {
            return obj;
        }
    }
    return nil;
}

+ (YSVLCTrack *)trackWithTracks:(NSArray<YSVLCTrack *> *)tracks index:(NSInteger)index
{
    for (YSVLCTrack *obj in tracks) {
        if (obj.index == index) {
            return obj;
        }
    }
    return nil;
}

+ (NSArray<YSVLCTrack *> *)tracksWithTracks:(NSArray<YSVLCTrack *> *)tracks type:(YSVLCMediaType)type
{
    NSMutableArray *array = [NSMutableArray array];
    for (YSVLCTrack *obj in tracks) {
        if (obj.type == type) {
            [array addObject:obj];
        }
    }
    return array.count ? [array copy] : nil;
}

@end
