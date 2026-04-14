//
//  YSVLCPacket+Internal.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/23.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCPacket.h"
#import "YSVLCCodecDescriptor.h"

@interface YSVLCPacket ()

/**
 *
 */
+ (instancetype)packet;

/**
 *
 */
@property (nonatomic, readonly) AVPacket *core;

/**
 *
 */
@property (nonatomic, strong) YSVLCCodecDescriptor *codecDescriptor;

/**
 *
 */
- (void)fill;

@end
