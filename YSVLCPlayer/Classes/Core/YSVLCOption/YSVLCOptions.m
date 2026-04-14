//
//  YSVLCOptions.m
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/29.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCOptions.h"

@implementation YSVLCOptions

+ (instancetype)sharedOptions
{
    static YSVLCOptions *obj = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        obj = [[YSVLCOptions alloc] init];
    });
    return obj;
}

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCOptions *obj = [[YSVLCOptions alloc] init];
    obj->_demuxer = self->_demuxer.copy;
    obj->_decoder = self->_decoder.copy;
    obj->_processor = self->_processor.copy;
    return obj;
}

- (instancetype)init
{
    if (self = [super init]) {
        self->_demuxer = [[YSVLCDemuxerOptions alloc] init];
        self->_decoder = [[YSVLCDecoderOptions alloc] init];
        self->_processor = [[YSVLCProcessorOptions alloc] init];
    }
    return self;
}

@end
