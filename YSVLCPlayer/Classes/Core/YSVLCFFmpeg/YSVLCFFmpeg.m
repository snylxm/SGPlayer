//
//  YSVLCFFmpeg.m
//  YSVLCPlayer
//
//  Created by Single on 2018/8/2.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCFFmpeg.h"

static void YSVLCFFmpegLogCallback(void * context, int level, const char * format, va_list args)
{
//    NSString * message = [[NSString alloc] initWithFormat:[NSString stringWithUTF8String:format] arguments:args];
//    NSLog(@"YSVLCFFLog : %@", message);
}

void YSVLCFFmpegSetupIfNeeded(void)
{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        av_log_set_callback(YSVLCFFmpegLogCallback);
        avformat_network_init();
    });
}
