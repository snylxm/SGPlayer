//
//  YSVLCPlayerHeader.h
//  YSVLCPlayer
//
//  Created by Single on 2019/8/14.
//  Copyright © 2019 single. All rights reserved.
//

#ifndef YSVLCPlayerHeader_h
#define YSVLCPlayerHeader_h

#import <Foundation/Foundation.h>

#if __has_include(<YSVLCPlayer/YSVLCPlayer.h>)

FOUNDATION_EXPORT double YSVLCPlayerVersionNumber;
FOUNDATION_EXPORT const unsigned char YSVLCPlayerVersionString[];

#import <YSVLCPlayer/YSVLCTime.h>
#import <YSVLCPlayer/YSVLCError.h>
#import <YSVLCPlayer/YSVLCDefines.h>

#import <YSVLCPlayer/YSVLCOptions.h>
#import <YSVLCPlayer/YSVLCDemuxerOptions.h>
#import <YSVLCPlayer/YSVLCDecoderOptions.h>
#import <YSVLCPlayer/YSVLCProcessorOptions.h>

#import <YSVLCPlayer/YSVLCAudioDescriptor.h>
#import <YSVLCPlayer/YSVLCVideoDescriptor.h>

#import <YSVLCPlayer/YSVLCAsset.h>
#import <YSVLCPlayer/YSVLCURLAsset.h>
#import <YSVLCPlayer/YSVLCMutableAsset.h>

#import <YSVLCPlayer/YSVLCTrack.h>
#import <YSVLCPlayer/YSVLCMutableTrack.h>
#import <YSVLCPlayer/YSVLCTrackSelection.h>

#import <YSVLCPlayer/YSVLCSegment.h>
#import <YSVLCPlayer/YSVLCURLSegment.h>
#import <YSVLCPlayer/YSVLCPaddingSegment.h>

#import <YSVLCPlayer/YSVLCDemuxable.h>
#import <YSVLCPlayer/YSVLCURLDemuxer.h>

#import <YSVLCPlayer/YSVLCPlayerItem.h>
#import <YSVLCPlayer/YSVLCFrameReader.h>
#import <YSVLCPlayer/YSVLCFrameOutput.h>
#import <YSVLCPlayer/YSVLCPacketOutput.h>

#import <YSVLCPlayer/YSVLCClock.h>
#import <YSVLCPlayer/YSVLCVRViewport.h>
#import <YSVLCPlayer/YSVLCAudioRenderer.h>
#import <YSVLCPlayer/YSVLCVideoRenderer.h>

#import <YSVLCPlayer/YSVLCData.h>
#import <YSVLCPlayer/YSVLCFrame.h>
#import <YSVLCPlayer/YSVLCCapacity.h>
#import <YSVLCPlayer/YSVLCAudioFrame.h>
#import <YSVLCPlayer/YSVLCVideoFrame.h>

#import <YSVLCPlayer/YSVLCProcessor.h>
#import <YSVLCPlayer/YSVLCAudioProcessor.h>
#import <YSVLCPlayer/YSVLCVideoProcessor.h>

#import <YSVLCPlayer/YSVLCSonic.h>
#import <YSVLCPlayer/YSVLCSWScale.h>
#import <YSVLCPlayer/YSVLCSWResample.h>
#import <YSVLCPlayer/YSVLCAudioMixer.h>
#import <YSVLCPlayer/YSVLCAudioMixerUnit.h>
#import <YSVLCPlayer/YSVLCAudioFormatter.h>

#import <YSVLCPlayer/YSVLCPLFView.h>
#import <YSVLCPlayer/YSVLCPLFImage.h>
#import <YSVLCPlayer/YSVLCPLFColor.h>
#import <YSVLCPlayer/YSVLCPLFObject.h>
#import <YSVLCPlayer/YSVLCPLFScreen.h>
#import <YSVLCPlayer/YSVLCPLFTargets.h>

#else

#import "YSVLCTime.h"
#import "YSVLCError.h"
#import "YSVLCDefines.h"

#import "YSVLCOptions.h"
#import "YSVLCDemuxerOptions.h"
#import "YSVLCDecoderOptions.h"
#import "YSVLCProcessorOptions.h"

#import "YSVLCAudioDescriptor.h"
#import "YSVLCVideoDescriptor.h"

#import "YSVLCAsset.h"
#import "YSVLCURLAsset.h"
#import "YSVLCMutableAsset.h"

#import "YSVLCTrack.h"
#import "YSVLCMutableTrack.h"
#import "YSVLCTrackSelection.h"

#import "YSVLCSegment.h"
#import "YSVLCURLSegment.h"
#import "YSVLCPaddingSegment.h"

#import "YSVLCDemuxable.h"
#import "YSVLCURLDemuxer.h"

#import "YSVLCPlayerItem.h"
#import "YSVLCFrameReader.h"
#import "YSVLCFrameOutput.h"
#import "YSVLCPacketOutput.h"

#import "YSVLCClock.h"
#import "YSVLCVRViewport.h"
#import "YSVLCAudioRenderer.h"
#import "YSVLCVideoRenderer.h"

#import "YSVLCData.h"
#import "YSVLCFrame.h"
#import "YSVLCCapacity.h"
#import "YSVLCAudioFrame.h"
#import "YSVLCVideoFrame.h"

#import "YSVLCProcessor.h"
#import "YSVLCAudioProcessor.h"
#import "YSVLCVideoProcessor.h"

#import "YSVLCSonic.h"
#import "YSVLCSWScale.h"
#import "YSVLCSWResample.h"
#import "YSVLCAudioMixer.h"
#import "YSVLCAudioMixerUnit.h"
#import "YSVLCAudioFormatter.h"

#import "YSVLCPLFView.h"
#import "YSVLCPLFImage.h"
#import "YSVLCPLFColor.h"
#import "YSVLCPLFObject.h"
#import "YSVLCPLFScreen.h"
#import "YSVLCPLFTargets.h"

#endif

#endif /* YSVLCPlayerHeader_h */
