//
//  YSVLCError.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/16.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSUInteger, YSVLCErrorCode) {
    YSVLCErrorCodeUnknown = 0,
    YSVLCErrorImmediateExitRequested,
    YSVLCErrorCodeNoValidFormat,
    YSVLCErrorCodeFormatNotSeekable,
    YSVLCErrorCodePacketOutputCancelSeek,
    YSVLCErrorCodeDemuxerEndOfFile,
    YSVLCErrorCodeInvlidTime,
};

typedef NS_ENUM(NSUInteger, YSVLCActionCode) {
    YSVLCActionCodeUnknown = 0,
    YSVLCActionCodeFormatCreate,
    YSVLCActionCodeFormatOpenInput,
    YSVLCActionCodeFormatFindStreamInfo,
    YSVLCActionCodeFormatSeekFrame,
    YSVLCActionCodeFormatReadFrame,
    YSVLCActionCodeFormatGetSeekable,
    YSVLCActionCodeCodecSetParametersToContext,
    YSVLCActionCodeCodecOpen2,
    YSVLCActionCodePacketOutputSeek,
    YSVLCActionCodeURLDemuxerFunnelNext,
    YSVLCActionCodeMutilDemuxerNext,
    YSVLCActionCodeSegmentDemuxerNext,
    YSVLCActionCodeNextFrame,
};

NSError * YSVLCGetFFError(int result, YSVLCActionCode operation);
NSError * YSVLCCreateError(NSUInteger code, YSVLCActionCode operation);
