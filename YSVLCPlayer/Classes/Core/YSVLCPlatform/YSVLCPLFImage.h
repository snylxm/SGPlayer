//
//  YSVLCPLFImage.h
//  YSVLCPlatform
//
//  Created by Single on 2017/2/24.
//  Copyright © 2017年 single. All rights reserved.
//

#import "YSVLCPLFObject.h"
#import <CoreVideo/CoreVideo.h>
#import <CoreImage/CoreImage.h>

#if YSVLCPLATFORM_TARGET_OS_MAC

typedef NSImage YSVLCPLFImage;

#elif YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV

typedef UIImage YSVLCPLFImage;

#endif

YSVLCPLFImage * YSVLCPLFImageWithCGImage(CGImageRef image);

// CVPixelBufferRef
YSVLCPLFImage * YSVLCPLFImageWithCVPixelBuffer(CVPixelBufferRef pixelBuffer);
CIImage * YSVLCPLFImageCIImageWithCVPexelBuffer(CVPixelBufferRef pixelBuffer);
CGImageRef YSVLCPLFImageCGImageWithCVPexelBuffer(CVPixelBufferRef pixelBuffer);

// RGB data buffer
YSVLCPLFImage * YSVLCPLFImageWithRGBData(uint8_t *rgb_data, int linesize, int width, int height);
CGImageRef YSVLCPLFImageCGImageWithRGBData(uint8_t *rgb_data, int linesize, int width, int height);
