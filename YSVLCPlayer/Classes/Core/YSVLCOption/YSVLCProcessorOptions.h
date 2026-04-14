//
//  YSVLCProcessorOptions.h
//  YSVLCPlayer
//
//  Created by Single on 2019/8/13.
//  Copyright © 2019 single. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface YSVLCProcessorOptions : NSObject <NSCopying>

/*!
 @property audioClass
 @abstract
    The audio frame processor class.
    Default is YSVLCAudioProcessor.
 */
@property (nonatomic, copy) Class audioClass;

/*!
 @property videoClass
 @abstract
    The video frame processor class.
    Default is YSVLCVideoProcessor.
 */
@property (nonatomic, copy) Class videoClass;

@end
