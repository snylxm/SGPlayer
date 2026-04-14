//
//  YSVLCError.m
//  YSVLCPlayer
//
//  Created by Single on 2018/1/16.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCError.h"
#import "YSVLCFFmpeg.h"

static NSString * const YSVLCErrorUserInfoKeyOperation = @"YSVLCErrorUserInfoKeyOperation";

NSError * YSVLCGetFFError(int result, YSVLCActionCode operation)
{
    if (result >= 0) {
        return nil;
    }
    char *data = malloc(256);
    av_strerror(result, data, 256);
    NSString *domain = [NSString stringWithFormat:@"YSVLCPlayer-Error-FFmpeg code : %d, mYSVLC : %s", result, data];
    free(data);
    if (result == AVERROR_EXIT) {
        result = YSVLCErrorImmediateExitRequested;
    } else if (result == AVERROR_EOF) {
        result = YSVLCErrorCodeDemuxerEndOfFile;
    }
    return [NSError errorWithDomain:domain code:result userInfo:@{YSVLCErrorUserInfoKeyOperation : @(operation)}];
}

NSError * YSVLCCreateError(NSUInteger code, YSVLCActionCode operation)
{
    return [NSError errorWithDomain:@"YSVLCPlayer-Error-YSVLCErrorCode" code:(NSInteger)code userInfo:@{YSVLCErrorUserInfoKeyOperation : @(operation)}];
}
