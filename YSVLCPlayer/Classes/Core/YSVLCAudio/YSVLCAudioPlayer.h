//
//  YSVLCAudioPlayer.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/16.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AudioToolbox/AudioToolbox.h>

@class YSVLCAudioPlayer;

@protocol YSVLCAudioPlayerDelegate <NSObject>

/**
 *
 */
- (void)audioPlayer:(YSVLCAudioPlayer *)player render:(const AudioTimeStamp *)timeStamp data:(AudioBufferList *)data numberOfFrames:(UInt32)numberOfFrames;

@optional
/**
 *
 */
- (void)audioPlayer:(YSVLCAudioPlayer *)player willRender:(const AudioTimeStamp *)timestamp;

/**
 *
 */
- (void)audioPlayer:(YSVLCAudioPlayer *)player didRender:(const AudioTimeStamp *)timestamp;

@end

@interface YSVLCAudioPlayer : NSObject

/**
 *  Delegate.
 */
@property (nonatomic, weak) id<YSVLCAudioPlayerDelegate> delegate;

/**
 *  Rate.
 */
@property (nonatomic) float rate;

/**
 *  Pitch.
 */
@property (nonatomic) float pitch;

/**
 *  Volume.
 */
@property (nonatomic) float volume;

/**
 *  ASBD.
 */
@property (nonatomic) AudioStreamBasicDescription asbd;

/**
 *  Playback.
 */
- (BOOL)isPlaying;

/**
 *  Play.
 */
- (void)play;

/**
 *  Pause.
 */
- (void)pause;

/**
 *  Flush.
 */
- (void)flush;

@end
