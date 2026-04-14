//
//  YSVLCDecodable.h
//  YSVLCPlayer
//
//  Created by Single on 2018/10/22.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCDecoderOptions.h"
#import "YSVLCPacket.h"
#import "YSVLCFrame.h"

@protocol YSVLCDecodable <NSObject>

/**
 *
 */
@property (nonatomic, strong) YSVLCDecoderOptions *options;

/**
 *
 */
- (NSArray<__kindof YSVLCFrame *> *)decode:(YSVLCPacket *)packet;

/**
 *
 */
- (NSArray<__kindof YSVLCFrame *> *)finish;

/**
 *
 */
- (void)flush;

@end
