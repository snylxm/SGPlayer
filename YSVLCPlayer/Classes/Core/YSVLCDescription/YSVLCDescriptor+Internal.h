//
//  YSVLCPacket+Internal.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/23.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCPacket.h"
#import "YSVLCFFmpeg.h"
#import "YSVLCAudioDescriptor.h"
#import "YSVLCVideoDescriptor.h"

@interface YSVLCAudioDescriptor ()

- (instancetype)initWithFrame:(AVFrame *)frame;

/*!
 @property channelLayout
 @abstract
    Indicates the channel layout.
 */
@property (nonatomic) AVChannelLayout channelLayout;

@end

@interface YSVLCVideoDescriptor ()

- (instancetype)initWithFrame:(AVFrame *)frame;

@end
