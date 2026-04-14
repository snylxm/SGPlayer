//
//  YSVLCAsset.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/8/10.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>

/*!
 @class YSVLCAsset
 @abstract
    Abstract class for assets.
 
 @discussion
    Use YSVLCURLAsset or YSVLCMutableAsset.
 */
@interface YSVLCAsset : NSObject <NSCopying>

/*!
 @method assetWithURL:
 @abstract
    Returns an instance of YSVLCAsset for inspection of a media resource.
 @result
    An instance of YSVLCAsset.
 
 @discussion
    Returns a newly allocated instance of a subclass of YSVLCAsset initialized with the specified URL.
 */
+ (instancetype)assetWithURL:(NSURL *)URL;

@end
