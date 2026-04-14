//
//  YSVLCAudioFormatter.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/30.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCAudioDescriptor.h"
#import "YSVLCAudioFrame.h"

@interface YSVLCAudioFormatter : NSObject

/**
 *
 */
@property (nonatomic, copy) YSVLCAudioDescriptor *descriptor;

/**
 *
 */
- (YSVLCAudioFrame *)format:(YSVLCAudioFrame *)frame;

/**
 *
 */
- (YSVLCAudioFrame *)finish;

/**
 *
 */
- (void)flush;

@end
