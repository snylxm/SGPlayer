//
//  YSVLCProcessorOptions.m
//  YSVLCPlayer
//
//  Created by Single on 2019/8/13.
//  Copyright © 2019 single. All rights reserved.
//

#import "YSVLCProcessorOptions.h"
#import "YSVLCAudioProcessor.h"
#import "YSVLCVideoProcessor.h"

@implementation YSVLCProcessorOptions

- (id)copyWithZone:(NSZone *)zone
{
    YSVLCProcessorOptions *obj = [[YSVLCProcessorOptions alloc] init];
    obj->_audioClass = self->_audioClass.copy;
    obj->_videoClass = self->_videoClass.copy;
    return obj;
}

- (instancetype)init
{
    if (self = [super init]) {
        self->_audioClass = [YSVLCAudioProcessor class];
        self->_videoClass = [YSVLCVideoProcessor class];
    }
    return self;
}

@end
