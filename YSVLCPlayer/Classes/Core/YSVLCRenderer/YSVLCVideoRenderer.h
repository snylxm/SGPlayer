//
//  YSVLCVideoRenderer.h
//  YSVLCPlayer
//
//  Created by Single on 2018/1/22.
//  Copyright © 2018年 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCVideoFrame.h"
#import "YSVLCVRViewport.h"
#import "YSVLCPLFImage.h"
#import "YSVLCPLFView.h"

typedef NS_ENUM(NSUInteger, YSVLCDisplayMode) {
    YSVLCDisplayModePlane = 0,
    YSVLCDisplayModeVR    = 1,
    YSVLCDisplayModeVRBox = 2,
};

typedef NS_ENUM(NSUInteger, YSVLCScalingMode) {
    YSVLCScalingModeResize           = 0,
    YSVLCScalingModeResizeAspect     = 1,
    YSVLCScalingModeResizeAspectFill = 2,
};

@interface YSVLCVideoRenderer : NSObject

/*!
 @method supportedPixelFormats
 @abstract
    Indicates all supported pixel formats.
*/
+ (NSArray<NSNumber *> *)supportedPixelFormats;

/*!
 @method isSupportedInputFormat:
 @abstract
    Indicates whether the input format is supported.
*/
+ (BOOL)isSupportedPixelFormat:(int)format;

/*!
 @property view
 @abstract
    Indicates the view that displays content.
 
 @discussion
    Main thread only.
 */
@property (nonatomic, strong) YSVLCPLFView *view;

/*!
 @property viewport
 @abstract
    Indicates the current vr viewport.
 
 @discussion
    Main thread only.
 */
@property (nonatomic, strong, readonly) YSVLCVRViewport *viewport;

/*!
 @property frameOutput
 @abstract
    Capture the video frame that will be rendered.
 
 @discussion
    Main thread only.
 */
@property (nonatomic, copy) void (^frameOutput)(YSVLCVideoFrame *frame);

/*!
 @property preferredFramesPerSecond
 @abstract
    Indicates how many frames are rendered in one second.
    Default is 30.
 
 @discussion
    Main thread only.
 */
@property (nonatomic) NSInteger preferredFramesPerSecond;

/*!
 @property scalingMode
 @abstract
    Indicates current scaling mode.
 
 @discussion
    Main thread only.
 */
@property (nonatomic) YSVLCScalingMode scalingMode;

/*!
 @property displayMode
 @abstract
    Indicates current display mode.
 
 @discussion
    Main thread only.
 */
@property (nonatomic) YSVLCDisplayMode displayMode;

/*!
 @method currentImage
 @abstract
    Generate a screenshot of the current view.
 
 @discussion
    Main thread only.
 */
- (YSVLCPLFImage *)currentImage;

/*!
 @method reset
 @abstract
    Reset the motion sensor state for VR mode.
 
 @discussion
    Main thread only.
 */
- (void)resetVRSensor;

@end
