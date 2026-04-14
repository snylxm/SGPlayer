//
//  YSVLCURLAsset.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/9/19.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCAsset.h"

@interface YSVLCURLAsset : YSVLCAsset

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/*!
 @method initWithURL:
 @abstract
    Initializes an YSVLCURLAsset with the given URL.
 */
- (instancetype)initWithURL:(NSURL *)URL;

/*!
 @property URL
 @abstract
    Indicates the URL of the asset.
 */
@property (nonatomic, copy, readonly) NSURL *URL;

@end
