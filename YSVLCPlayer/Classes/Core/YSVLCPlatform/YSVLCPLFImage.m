//
//  YSVLCPLFImage.m
//  YSVLCPlatform
//
//  Created by Single on 2017/2/24.
//  Copyright © 2017年 single. All rights reserved.
//

#import "YSVLCPLFImage.h"

#if YSVLCPLATFORM_TARGET_OS_MAC

YSVLCPLFImage * YSVLCPLFImageWithCGImage(CGImageRef image)
{
    return [[NSImage alloc] initWithCGImage:image size:CGSizeMake(CGImageGetWidth(image), CGImageGetHeight(image))];
}

YSVLCPLFImage * YSVLCPLFImageWithCVPixelBuffer(CVPixelBufferRef pixelBuffer)
{
    CIImage *ciImage = YSVLCPLFImageCIImageWithCVPexelBuffer(pixelBuffer);
    if (!ciImage) return nil;
    NSCIImageRep *imageRep = [NSCIImageRep imageRepWithCIImage:ciImage];
    NSImage *image = [[NSImage alloc] initWithSize:imageRep.size];
    [image addRepresentation:imageRep];
    return image;
}

CIImage * YSVLCPLFImageCIImageWithCVPexelBuffer(CVPixelBufferRef pixelBuffer)
{
    if (@available(macOS 10.11, *)) {
        CIImage *image = [CIImage imageWithCVPixelBuffer:pixelBuffer];
        return image;
    } else {
        return nil;
    }
}

#elif YSVLCPLATFORM_TARGET_OS_IPHONE_OR_TV

YSVLCPLFImage * YSVLCPLFImageWithCGImage(CGImageRef image)
{
    return [UIImage imageWithCGImage:image];
}

YSVLCPLFImage * YSVLCPLFImageWithCVPixelBuffer(CVPixelBufferRef pixelBuffer)
{
    CIImage *ciImage = YSVLCPLFImageCIImageWithCVPexelBuffer(pixelBuffer);
    if (!ciImage) return nil;
    return [UIImage imageWithCIImage:ciImage];
}

CIImage * YSVLCPLFImageCIImageWithCVPexelBuffer(CVPixelBufferRef pixelBuffer)
{
    CIImage *image = [CIImage imageWithCVPixelBuffer:pixelBuffer];
    return image;
}

#endif

CGImageRef YSVLCPLFImageCGImageWithCVPexelBuffer(CVPixelBufferRef pixelBuffer)
{
    CVPixelBufferLockBaseAddress(pixelBuffer, 0);
    
    size_t count = CVPixelBufferGetPlaneCount(pixelBuffer);
    if (count > 1) {
        CVPixelBufferUnlockBaseAddress(pixelBuffer, 0);
        return nil;
    }

    uint8_t *baseAddress = (uint8_t *)CVPixelBufferGetBaseAddress(pixelBuffer);
    size_t bytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer);
    size_t width = CVPixelBufferGetWidth(pixelBuffer);
    size_t height = CVPixelBufferGetHeight(pixelBuffer);
    
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(baseAddress,
                                                 width,
                                                 height,
                                                 8,
                                                 bytesPerRow,
                                                 colorSpace,
                                                 kCGBitmapByteOrder32Little | kCGImageAlphaPremultipliedFirst);
    
    CGImageRef imageRef = CGBitmapContextCreateImage(context);
    
    CGColorSpaceRelease(colorSpace);
    CGContextRelease(context);
    
    CVPixelBufferUnlockBaseAddress(pixelBuffer, 0);
    
    return imageRef;
}

YSVLCPLFImage * YSVLCPLFImageWithRGBData(uint8_t *rgb_data, int linesize, int width, int height)
{
    CGImageRef imageRef = YSVLCPLFImageCGImageWithRGBData(rgb_data, linesize, width, height);
    if (!imageRef) return nil;
    YSVLCPLFImage *image = YSVLCPLFImageWithCGImage(imageRef);
    CGImageRelease(imageRef);
    return image;
}

CGImageRef YSVLCPLFImageCGImageWithRGBData(uint8_t *rgb_data, int linesize, int width, int height)
{
    CFDataRef data = CFDataCreate(kCFAllocatorDefault, rgb_data, linesize * height);
    CGDataProviderRef provider = CGDataProviderCreateWithCFData(data);
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    CGImageRef imageRef = CGImageCreate(width,
                                       height,
                                       8,
                                       24,
                                       linesize,
                                       colorSpace,
                                       kCGBitmapByteOrderDefault,
                                       provider,
                                       NULL,
                                       NO,
                                       kCGRenderingIntentDefault);
    CGColorSpaceRelease(colorSpace);
    CGDataProviderRelease(provider);
    CFRelease(data);
    
    return imageRef;
}

