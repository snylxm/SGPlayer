//
//  SGVideoItem.h
//  demo-common
//
//  Created by Single on 2017/3/15.
//  Copyright © 2017年 single. All rights reserved.
//

#import <YSVLCPlayer/YSVLCPlayer.h>

@interface SGVideoItem : NSObject

@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) YSVLCAsset *asset;
@property (nonatomic) YSVLCDisplayMode displayMode;

+ (NSArray<SGVideoItem *> *)videoItems;

@end

