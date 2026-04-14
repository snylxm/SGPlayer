//
//  SGVideoItem.m
//  demo-common
//
//  Created by Single on 2017/3/15.
//  Copyright © 2017年 single. All rights reserved.
//

#import "SGVideoItem.h"

@implementation SGVideoItem

+ (NSArray<SGVideoItem *> *)videoItems
{
    NSURL *i_see_fire = [[NSBundle mainBundle] URLForResource:@"i-see-fire" withExtension:@"mp4"];
    NSURL *google_help_vr = [[NSBundle mainBundle] URLForResource:@"google-help-vr" withExtension:@"mp4"];
    NSURL *ani_file = [[NSBundle mainBundle] URLForResource:@"ani" withExtension:@"mp4"];

    NSMutableArray *items = [NSMutableArray array];
    {
        SGVideoItem *item = [[SGVideoItem alloc] init];
        item.name = @"ys";
        item.asset = [YSVLCAsset assetWithURL:[NSURL URLWithString:@"http://127.0.0.1:9527/ysDocuments/downloadCache/63A8A87F63A58992D1E0D20E8B01DC77/index.m3u8"]];
        item.displayMode = YSVLCDisplayModePlane;
        [items addObject:item];
        
    }
    {
        SGVideoItem *item = [[SGVideoItem alloc] init];
        item.name = @"ani";
        item.asset = [YSVLCAsset assetWithURL:ani_file];
        item.displayMode = YSVLCDisplayModePlane;
        [items addObject:item];
    }
    {
        SGVideoItem *item = [[SGVideoItem alloc] init];
        item.name = @"I See Fire";
        item.asset = [YSVLCAsset assetWithURL:i_see_fire];
        item.displayMode = YSVLCDisplayModePlane;
        [items addObject:item];
    }
    {
        YSVLCMutableAsset *asset = [[YSVLCMutableAsset alloc] init];
        YSVLCMutableTrack *track = [asset addTrack:YSVLCMediaTypeVideo];
        YSVLCSegment *segment = [YSVLCSegment segmentWithURL:i_see_fire index:0];
        [track appendSegment:segment];
        
        SGVideoItem *item = [[SGVideoItem alloc] init];
        item.name = @"I See Fire, Video Track";
        item.asset = asset;
        item.displayMode = YSVLCDisplayModePlane;
        [items addObject:item];
    }
    {
        YSVLCMutableAsset *asset = [[YSVLCMutableAsset alloc] init];
        YSVLCMutableTrack *track = [asset addTrack:YSVLCMediaTypeAudio];
        YSVLCSegment *segment = [YSVLCSegment segmentWithURL:i_see_fire index:1];
        [track appendSegment:segment];
        
        SGVideoItem *item = [[SGVideoItem alloc] init];
        item.name = @"I See Fire, Audio Track";
        item.asset = asset;
        item.displayMode = YSVLCDisplayModePlane;
        [items addObject:item];
    }
    {
        CMTime scale = kCMTimeInvalid;
        CMTimeRange timeRange = CMTimeRangeMake(CMTimeMake(30, 1), CMTimeMake(10, 1));
        
        YSVLCMutableAsset *asset = [[YSVLCMutableAsset alloc] init];
        {
            YSVLCMutableTrack *track = [asset addTrack:YSVLCMediaTypeAudio];
            YSVLCSegment *segment = [YSVLCSegment segmentWithURL:i_see_fire index:1 timeRange:timeRange scale:scale];
            [track appendSegment:segment];
        }
        {
            YSVLCMutableTrack *track = [asset addTrack:YSVLCMediaTypeVideo];
            YSVLCSegment *segment = [YSVLCSegment segmentWithURL:i_see_fire index:0 timeRange:timeRange scale:scale];
            [track appendSegment:segment];
        }
        
        SGVideoItem *item = [[SGVideoItem alloc] init];
        item.name = @"I See Fire, Range: 30s-40s";
        item.asset = asset;
        item.displayMode = YSVLCDisplayModePlane;
        [items addObject:item];
    }
    {
        CMTime scale = CMTimeMake(1, 2);
        CMTimeRange timeRange = CMTimeRangeMake(CMTimeMake(30, 1), CMTimeMake(20, 1));
        
        YSVLCMutableAsset *asset = [[YSVLCMutableAsset alloc] init];
        {
            YSVLCMutableTrack *track = [asset addTrack:YSVLCMediaTypeAudio];
            YSVLCSegment *segment = [YSVLCSegment segmentWithURL:i_see_fire index:1 timeRange:timeRange scale:scale];
            [track appendSegment:segment];
        }
        {
            YSVLCMutableTrack *track = [asset addTrack:YSVLCMediaTypeVideo];
            YSVLCSegment *segment = [YSVLCSegment segmentWithURL:i_see_fire index:0 timeRange:timeRange scale:scale];
            [track appendSegment:segment];
        }
        
        SGVideoItem *item = [[SGVideoItem alloc] init];
        item.name = @"I See Fire, Range: 30s-50s, Scale: 0.5";
        item.asset = asset;
        item.displayMode = YSVLCDisplayModePlane;
        [items addObject:item];
    }
    {
        YSVLCMutableAsset *asset = [[YSVLCMutableAsset alloc] init];
        {
            YSVLCMutableTrack *track = [asset addTrack:YSVLCMediaTypeAudio];
            YSVLCSegment *segment1 = [YSVLCURLSegment segmentWithURL:i_see_fire index:1];
            YSVLCSegment *segment2 = [YSVLCURLSegment segmentWithURL:google_help_vr index:1];
            [track appendSegment:segment1];
            [track appendSegment:segment2];
        }
        {
            YSVLCMutableTrack *track = [asset addTrack:YSVLCMediaTypeVideo];
            YSVLCSegment *segment1 = [YSVLCURLSegment segmentWithURL:i_see_fire index:0];
            YSVLCSegment *segment2 = [YSVLCURLSegment segmentWithURL:google_help_vr index:0];
            [track appendSegment:segment1];
            [track appendSegment:segment2];
        }
        
        SGVideoItem *item = [[SGVideoItem alloc] init];
        item.name = @"I See Fire + Google Help";
        item.asset = asset;
        item.displayMode = YSVLCDisplayModePlane;
        [items addObject:item];
    }
    {
        SGVideoItem *item = [[SGVideoItem alloc] init];
        item.name = @"Google Help VR";
        item.asset = [YSVLCAsset assetWithURL:google_help_vr];
        item.displayMode = YSVLCDisplayModeVR;
        [items addObject:item];
    }
    return items;
}

@end
