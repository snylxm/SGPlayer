//
//  YSVLCPlayViewController.m
//  demo-ios
//
//  Created by Single on 2017/3/15.
//  Copyright © 2017年 single. All rights reserved.
//

#import "SGPlayViewController.h"

@interface SGPlayViewController ()

@property (nonatomic, assign) BOOL seeking;
@property (nonatomic, strong) YSVLCPlayer *player;

@property (weak, nonatomic) IBOutlet UILabel *stateLabel;
@property (weak, nonatomic) IBOutlet UILabel *durationLabel;
@property (weak, nonatomic) IBOutlet UILabel *currentTimeLabel;
@property (weak, nonatomic) IBOutlet UISlider *progressSilder;

@end

@implementation SGPlayViewController

- (instancetype)init
{
    if (self = [super init]) {
        self.player = [[YSVLCPlayer alloc] init];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(infoChanged:) name:YSVLCPlayerDidChangeInfosNotification object:self.player];
    }
    return self;
}

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.player.videoRenderer.view = self.view;
    self.player.videoRenderer.displayMode = self.videoItem.displayMode;
    [self.player replaceWithAsset:self.videoItem.asset];
    [self.player play];
}

#pragma mark - YSVLCPlayer Notifications

- (void)infoChanged:(NSNotification *)notification
{
    YSVLCTimeInfo time = [YSVLCPlayer timeInfoFromUserInfo:notification.userInfo];
    YSVLCStateInfo state = [YSVLCPlayer stateInfoFromUserInfo:notification.userInfo];
    YSVLCInfoAction action = [YSVLCPlayer infoActionFromUserInfo:notification.userInfo];
    if (action & YSVLCInfoActionTime) {
        if (action & YSVLCInfoActionTimePlayback && !(state.playback & YSVLCPlaybackStateSeeking) && !self.seeking && !self.progressSilder.isTracking) {
            self.progressSilder.value = CMTimeGetSeconds(time.playback) / CMTimeGetSeconds(time.duration);
            self.currentTimeLabel.text = [self timeStringFromSeconds:CMTimeGetSeconds(time.playback)];
        }
        if (action & YSVLCInfoActionTimeDuration) {
            self.durationLabel.text = [self timeStringFromSeconds:CMTimeGetSeconds(time.duration)];
        }
    }
    if (action & YSVLCInfoActionState) {
        if (state.playback & YSVLCPlaybackStateFinished) {
            self.stateLabel.text = @"Finished";
        } else if (state.playback & YSVLCPlaybackStatePlaying) {
            self.stateLabel.text = @"Playing";
        } else {
            self.stateLabel.text = @"Paused";
        }
    }
}

#pragma mark - Actions

- (IBAction)back:(id)sender
{
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)play:(id)sender
{
    [self.player play];
}

- (IBAction)pause:(id)sender
{
    [self.player pause];
}

- (IBAction)progressTouchUp:(id)sender
{
    CMTime time = CMTimeMultiplyByFloat64(self.player.currentItem.duration, self.progressSilder.value);
    if (!CMTIME_IS_NUMERIC(time)) {
        time = kCMTimeZero;
    }
    self.seeking = YES;
    [self.player seekToTime:time result:^(CMTime time, NSError *error) {
        self.seeking = NO;
    }];
}

#pragma mark - Tools

- (NSString *)timeStringFromSeconds:(CGFloat)seconds
{
    return [NSString stringWithFormat:@"%ld:%.2ld", (long)seconds / 60, (long)seconds % 60];
}

@end
