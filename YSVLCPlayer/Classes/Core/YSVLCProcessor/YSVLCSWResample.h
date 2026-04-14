//
//  YSVLCSWResample.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/30.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCAudioDescriptor.h"

@interface YSVLCSWResample : NSObject

/**
 *
 */
@property (nonatomic, copy) YSVLCAudioDescriptor *inputDescriptor;
@property (nonatomic, copy) YSVLCAudioDescriptor *outputDescriptor;

/**
 *
 */
- (BOOL)open;

/**
 *
 */
- (int)write:(uint8_t **)data nb_samples:(int)nb_samples;

/**
 *
 */
- (int)read:(uint8_t **)data nb_samples:(int)nb_samples;

/**
 *
 */
- (int)delay;

@end
