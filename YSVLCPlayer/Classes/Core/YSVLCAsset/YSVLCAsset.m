//
//  YSVLCAsset.m
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/8/10.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCAsset.h"
#import "YSVLCAsset+Internal.h"
#import "YSVLCURLAsset.h"

@implementation YSVLCAsset

+ (instancetype)assetWithURL:(NSURL *)URL
{
    return [[YSVLCURLAsset alloc] initWithURL:URL];
}

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCAsset *obj = [[self.class alloc] init];
    return obj;
}

- (id<YSVLCDemuxable>)newDemuxer
{
    NSAssert(NO, @"Subclass only.");
    return nil;
}

@end
