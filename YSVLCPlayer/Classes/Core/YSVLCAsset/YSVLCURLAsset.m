//
//  YSVLCURLAsset.m
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/9/19.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCURLAsset.h"
#import "YSVLCAsset+Internal.h"
#import "YSVLCURLDemuxer.h"

@implementation YSVLCURLAsset

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCURLAsset *obj = [super copyWithZone:zone];
    obj->_URL = [self->_URL copy];
    return obj;
}

- (instancetype)initWithURL:(NSURL *)URL
{
    if (self = [super init]) {
        self->_URL = [URL copy];
    }
    return self;
}

- (id<YSVLCDemuxable>)newDemuxer
{
    return [[YSVLCURLDemuxer alloc] initWithURL:self->_URL];
}

@end
