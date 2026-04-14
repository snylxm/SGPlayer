//
//  YSVLCVideoRenderer.m
//  YSVLCPlayer
//
//  Created by Single on 2018/1/22.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCVideoRenderer.h"
#import "YSVLCRenderer+Internal.h"
#import "YSVLCVRProjection.h"
#import "YSVLCRenderTimer.h"
#import "YSVLCOptions.h"
#import "YSVLCMapping.h"
#import "YSVLCMetal.h"
#import "YSVLCMacro.h"
#import "YSVLCLock.h"

@interface YSVLCVideoRenderer () <MTKViewDelegate>

{
    struct {
        YSVLCRenderableState state;
        BOOL hasNewFrame;
        NSUInteger framesFetched;
        NSUInteger framesDisplayed;
        NSTimeInterval currentFrameEndTime;
        NSTimeInterval currentFrameBeginTime;
    } _flags;
    YSVLCCapacity _capacity;
}

@property (nonatomic, strong, readonly) NSLock *lock;
@property (nonatomic, strong, readonly) YSVLCClock *clock;
@property (nonatomic, strong, readonly) YSVLCRenderTimer *fetchTimer;
@property (nonatomic, strong, readonly) YSVLCVideoFrame *currentFrame;
@property (nonatomic, strong, readonly) YSVLCVRProjection *matrixMaker;

@property (nonatomic, strong, readonly) MTKView *metalView;
@property (nonatomic, strong, readonly) YSVLCMetalModel *planeModel;
@property (nonatomic, strong, readonly) YSVLCMetalModel *sphereModel;
@property (nonatomic, strong, readonly) YSVLCMetalRenderer *renderer;
@property (nonatomic, strong, readonly) YSVLCMetalProjection *projection1;
@property (nonatomic, strong, readonly) YSVLCMetalProjection *projection2;
@property (nonatomic, strong, readonly) YSVLCMetalRenderPipeline *pipeline;
@property (nonatomic, strong, readonly) YSVLCMetalTextureLoader *textureLoader;
@property (nonatomic, strong, readonly) YSVLCMetalRenderPipelinePool *pipelinePool;

@end

@implementation YSVLCVideoRenderer

@synthesize rate = _rate;
@synthesize delegate = _delegate;

+ (NSArray<NSNumber *> *)supportedPixelFormats
{
    return @[
        @(AV_PIX_FMT_BGRA),
        @(AV_PIX_FMT_NV12),
        @(AV_PIX_FMT_YUV420P),
    ];
}

+ (BOOL)isSupportedPixelFormat:(int)format
{
    for (NSNumber *obj in [self supportedPixelFormats]) {
        if (format == obj.intValue) {
            return YES;
        }
    }
    return NO;
}

- (instancetype)init
{
    NSAssert(NO, @"Invalid Function.");
    return nil;
}

- (instancetype)initWithClock:(YSVLCClock *)clock
{
    if (self = [super init]) {
        self->_clock = clock;
        self->_rate = 1.0;
        self->_lock = [[NSLock alloc] init];
        self->_capacity = YSVLCCapacityCreate();
        self->_preferredFramesPerSecond = 30;
        self->_displayMode = YSVLCDisplayModePlane;
        self->_scalingMode = YSVLCScalingModeResizeAspect;
        self->_matrixMaker = [[YSVLCVRProjection alloc] init];
    }
    return self;
}

- (void)dealloc
{
    [self performSelectorOnMainThread:@selector(destoryDrawingLoop)
                           withObject:nil
                        waitUntilDone:YES];
    [self->_currentFrame unlock];
    self->_currentFrame = nil;
}

#pragma mark - Setter & Getter

- (YSVLCBlock)setState:(YSVLCRenderableState)state
{
    if (self->_flags.state == state) {
        return ^{};
    }
    self->_flags.state = state;
    return ^{
        [self->_delegate renderable:self didChangeState:state];
    };
}

- (YSVLCRenderableState)state
{
    __block YSVLCRenderableState ret = YSVLCRenderableStateNone;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_flags.state;
    });
    return ret;
}

- (YSVLCCapacity)capacity
{
    __block YSVLCCapacity ret;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_capacity;
    });
    return ret;
}

- (void)setRate:(Float64)rate
{
    YSVLCLockEXE00(self->_lock, ^{
        self->_rate = rate;
    });
}

- (Float64)rate
{
    __block Float64 ret = 1.0;
    YSVLCLockEXE00(self->_lock, ^{
        ret = self->_rate;
    });
    return ret;
}

- (YSVLCVRViewport *)viewport
{
    return self->_matrixMaker.viewport;
}

- (YSVLCPLFImage *)currentImage
{
    __block YSVLCPLFImage *ret = nil;
    YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_currentFrame != nil;
    }, ^YSVLCBlock {
        YSVLCVideoFrame *frame = self->_currentFrame;
        [frame lock];
        return ^{
            ret = [frame image];
            [frame unlock];
        };
    }, ^BOOL(YSVLCBlock block) {
        block();
        return YES;
    });
    return ret;
}

#pragma mark - Interface

- (BOOL)open
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return self->_flags.state == YSVLCRenderableStateNone;
    }, ^YSVLCBlock {
        return [self setState:YSVLCRenderableStatePaused];
    }, ^BOOL(YSVLCBlock block) {
        block();
        [self performSelectorOnMainThread:@selector(setupDrawingLoop)
                               withObject:nil
                            waitUntilDone:YES];
        return YES;
    });
}

- (BOOL)close
{
    return YSVLCLockEXE11(self->_lock, ^YSVLCBlock {
        YSVLCBlock b1 = [self setState:YSVLCRenderableStateNone];
        [self->_currentFrame unlock];
        self->_currentFrame = nil;
        self->_flags.hasNewFrame = NO;
        self->_flags.framesFetched = 0;
        self->_flags.framesDisplayed = 0;
        self->_flags.currentFrameEndTime = 0;
        self->_flags.currentFrameBeginTime = 0;
        self->_capacity = YSVLCCapacityCreate();
        return ^{b1();};
    }, ^BOOL(YSVLCBlock block) {
        [self performSelectorOnMainThread:@selector(destoryDrawingLoop)
                               withObject:nil
                            waitUntilDone:YES];
        block();
        return YES;
    });
}

- (BOOL)pause
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return
        self->_flags.state == YSVLCRenderableStateRendering ||
        self->_flags.state == YSVLCRenderableStateFinished;
    }, ^YSVLCBlock {
        return [self setState:YSVLCRenderableStatePaused];
    }, ^BOOL(YSVLCBlock block) {
        self->_metalView.paused = NO;
        self->_fetchTimer.paused = NO;
        return YES;
    });
}

- (BOOL)resume
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return
        self->_flags.state == YSVLCRenderableStatePaused ||
        self->_flags.state == YSVLCRenderableStateFinished;
    }, ^YSVLCBlock {
        return [self setState:YSVLCRenderableStateRendering];
    }, ^BOOL(YSVLCBlock block) {
        self->_metalView.paused = NO;
        self->_fetchTimer.paused = NO;
        return YES;
    });
}

- (BOOL)flush
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return
        self->_flags.state == YSVLCRenderableStatePaused ||
        self->_flags.state == YSVLCRenderableStateRendering ||
        self->_flags.state == YSVLCRenderableStateFinished;
    }, ^YSVLCBlock {
        [self->_currentFrame unlock];
        self->_currentFrame = nil;
        self->_flags.hasNewFrame = NO;
        self->_flags.framesFetched = 0;
        self->_flags.framesDisplayed = 0;
        self->_flags.currentFrameEndTime = 0;
        self->_flags.currentFrameBeginTime = 0;
        return nil;
    }, ^BOOL(YSVLCBlock block) {
        self->_metalView.paused = NO;
        self->_fetchTimer.paused = NO;
        return YES;
    });
}

- (BOOL)finish
{
    return YSVLCLockCondEXE11(self->_lock, ^BOOL {
        return
        self->_flags.state == YSVLCRenderableStateRendering ||
        self->_flags.state == YSVLCRenderableStatePaused;
    }, ^YSVLCBlock {
        return [self setState:YSVLCRenderableStateFinished];
    }, ^BOOL(YSVLCBlock block) {
        self->_metalView.paused = NO;
        self->_fetchTimer.paused = NO;
        return YES;
    });
}

#pragma mark - Fecth

- (void)fetchTimerHandler
{
    BOOL shouldFetch = NO;
    BOOL shouldPause = NO;
    [self->_lock lock];
    if (self->_flags.state == YSVLCRenderableStateRendering ||
        (self->_flags.state == YSVLCRenderableStatePaused &&
         self->_flags.framesFetched == 0)) {
        shouldFetch = YES;
    } else if (self->_flags.state != YSVLCRenderableStateRendering) {
        shouldPause = YES;
    }
    [self->_lock unlock];
    if (shouldPause) {
        self->_fetchTimer.paused = YES;
    }
    if (!shouldFetch) {
        return;
    }
    __block NSUInteger framesFetched = 0;
    __block NSTimeInterval currentMediaTime = CACurrentMediaTime();
    YSVLCWeakify(self)
    YSVLCVideoFrame *newFrame = [self->_delegate renderable:self fetchFrame:^BOOL(CMTime *desire, BOOL *drop) {
        YSVLCStrongify(self)
        return YSVLCLockCondEXE10(self->_lock, ^BOOL {
            framesFetched = self->_flags.framesFetched;
            return self->_currentFrame && framesFetched != 0;
        }, ^YSVLCBlock {
            return ^{
                currentMediaTime = CACurrentMediaTime();
                *desire = self->_clock.currentTime;
                *drop = YES;
            };
        });
    }];
    YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return !newFrame || framesFetched == self->_flags.framesFetched;
    }, ^YSVLCBlock {
        YSVLCBlock b1 = ^{}, b2 = ^{}, b3 = ^{};
        YSVLCCapacity capacity = YSVLCCapacityCreate();
        if (newFrame) {
            [newFrame lock];
            CMTime time = newFrame.timeStamp;
            CMTime duration = CMTimeMultiplyByFloat64(newFrame.duration, self->_rate);
            capacity.duration = duration;
            [self->_currentFrame unlock];
            self->_currentFrame = newFrame;
            self->_flags.hasNewFrame = YES;
            self->_flags.framesFetched += 1;
            self->_flags.currentFrameBeginTime = currentMediaTime;
            self->_flags.currentFrameEndTime = currentMediaTime + CMTimeGetSeconds(duration);
            if (self->_frameOutput) {
                [newFrame lock];
                b1 = ^{
                    self->_frameOutput(newFrame);
                    [newFrame unlock];
                };
            }
            b2 = ^{
                [self->_clock setVideoTime:time];
            };
        } else if (currentMediaTime < self->_flags.currentFrameEndTime) {
            CMTime time = self->_currentFrame.timeStamp;
            time = CMTimeAdd(time, YSVLCCMTimeMakeWithSeconds(currentMediaTime - self->_flags.currentFrameBeginTime));
            capacity.duration = YSVLCCMTimeMakeWithSeconds(self->_flags.currentFrameEndTime - currentMediaTime);
            b2 = ^{
                [self->_clock setVideoTime:time];
            };
        }
        if (!YSVLCCapacityIsEqual(self->_capacity, capacity)) {
            self->_capacity = capacity;
            b3 = ^{
                [self->_delegate renderable:self didChangeCapacity:capacity];
            };
        }
        return ^{b1(); b2(); b3();};
    });
    [newFrame unlock];
}

#pragma mark - MTKViewDelegate

- (void)drawInMTKView:(MTKView *)view
{
    if (!view.superview ||
        (view.frame.size.width <= 1 &&
         view.frame.size.height <= 1)) {
        return;
    }
    [self->_lock lock];
    YSVLCVideoFrame *frame = self->_currentFrame;
    YSVLCRational presentationSize = frame.descriptor.presentationSize;
    if (!frame ||
        presentationSize.num == 0 ||
        presentationSize.den == 0) {
        [self->_lock unlock];
        return;
    }
    BOOL shouldDraw = NO;
    if (self->_flags.hasNewFrame ||
        self->_flags.framesDisplayed == 0 ||
        (self->_displayMode == YSVLCDisplayModeVR ||
         self->_displayMode == YSVLCDisplayModeVRBox)) {
            shouldDraw = YES;
    }
    if (!shouldDraw) {
        BOOL shouldPause = self->_flags.state != YSVLCRenderableStateRendering;
        [self->_lock unlock];
        if (shouldPause) {
            self->_metalView.paused = YES;
        }
        return;
    }
    NSUInteger framesFetched = self->_flags.framesFetched;
    [frame lock];
    [self->_lock unlock];
    YSVLCDisplayMode displayMode = self->_displayMode;
    YSVLCMetalModel *model = displayMode == YSVLCDisplayModePlane ? self->_planeModel : self->_sphereModel;
    YSVLCMetalRenderPipeline *pipeline = [self->_pipelinePool pipelineWithCVPixelFormat:frame.descriptor.cv_format];
    if (!model || !pipeline) {
        [frame unlock];
        return;
    }
    GLKMatrix4 baseMatrix = GLKMatrix4Identity;
    NSInteger rotate = [frame.metadata[@"rotate"] integerValue];
    if (rotate && (rotate % 90) == 0) {
        float radians = GLKMathDegreesToRadians(-rotate);
        baseMatrix = GLKMatrix4RotateZ(baseMatrix, radians);
        YSVLCRational size = {
            presentationSize.num * ABS(cos(radians)) + presentationSize.den * ABS(sin(radians)),
            presentationSize.num * ABS(sin(radians)) + presentationSize.den * ABS(cos(radians)),
        };
        presentationSize = size;
    }
    NSArray<id<MTLTexture>> *textures = nil;
    if (frame.pixelBuffer) {
        textures = [self->_textureLoader texturesWithCVPixelBuffer:frame.pixelBuffer];
    } else {
        textures = [self->_textureLoader texturesWithCVPixelFormat:frame.descriptor.cv_format
                                                             width:frame.descriptor.width
                                                            height:frame.descriptor.height
                                                             bytes:(void **)frame.data
                                                       bytesPerRow:frame.linesize];
    }
    [frame unlock];
    if (!textures.count) {
        return;
    }
    MTLViewport viewports[2] = {};
    NSArray<YSVLCMetalProjection *> *projections = nil;
    CGSize drawableSize = [self->_metalView drawableSize];
    id <CAMetalDrawable> drawable = [self->_metalView currentDrawable];
    if (drawableSize.width == 0 || drawableSize.height == 0) {
        return;
    }
    MTLSize textureSize = MTLSizeMake(presentationSize.num, presentationSize.den, 0);
    MTLSize layerSize = MTLSizeMake(drawable.texture.width, drawable.texture.height, 0);
    switch (displayMode) {
        case YSVLCDisplayModePlane: {
            self->_projection1.matrix = baseMatrix;
            projections = @[self->_projection1];
            viewports[0] = [YSVLCMetalViewport viewportWithLayerSize:layerSize textureSize:textureSize mode:YSVLCScaling2Viewport(self->_scalingMode)];
        }
            break;
        case YSVLCDisplayModeVR: {
            GLKMatrix4 matrix = GLKMatrix4Identity;
            Float64 aspect = (Float64)drawable.texture.width / drawable.texture.height;
            if (![self->_matrixMaker matrixWithAspect:aspect matrix1:&matrix]) {
                break;
            }
            self->_projection1.matrix = GLKMatrix4Multiply(baseMatrix, matrix);
            projections = @[self->_projection1];
            viewports[0] = [YSVLCMetalViewport viewportWithLayerSize:layerSize];
        }
            break;
        case YSVLCDisplayModeVRBox: {
            GLKMatrix4 matrix1 = GLKMatrix4Identity;
            GLKMatrix4 matrix2 = GLKMatrix4Identity;
            Float64 aspect = (Float64)drawable.texture.width / drawable.texture.height / 2.0;
            if (![self->_matrixMaker matrixWithAspect:aspect matrix1:&matrix1 matrix2:&matrix2]) {
                break;
            }
            self->_projection1.matrix = GLKMatrix4Multiply(baseMatrix, matrix1);
            self->_projection2.matrix = GLKMatrix4Multiply(baseMatrix, matrix2);
            projections = @[self->_projection1, self->_projection2];
            viewports[0] = [YSVLCMetalViewport viewportWithLayerSizeForLeft:layerSize];
            viewports[1] = [YSVLCMetalViewport viewportWithLayerSizeForRight:layerSize];
        }
            break;
    }
    if (projections.count) {
        id<MTLCommandBuffer> commandBuffer = [self.renderer drawModel:model
                                                            viewports:viewports
                                                             pipeline:pipeline
                                                          projections:projections
                                                        inputTextures:textures
                                                        outputTexture:drawable.texture];
        [commandBuffer presentDrawable:drawable];
        [commandBuffer commit];
        [self->_lock lock];
        if (self->_flags.framesFetched == framesFetched) {
            self->_flags.framesDisplayed += 1;
            self->_flags.hasNewFrame = NO;
        }
        [self->_lock unlock];
    }
}

- (void)mtkView:(MTKView *)view drawableSizeWillChange:(CGSize)size
{
    YSVLCLockCondEXE10(self->_lock, ^BOOL {
        return
        self->_flags.state == YSVLCRenderableStateRendering ||
        self->_flags.state == YSVLCRenderableStatePaused ||
        self->_flags.state == YSVLCRenderableStateFinished;
    }, ^YSVLCBlock{
        self->_flags.framesDisplayed = 0;
        return ^{
            self->_metalView.paused = NO;
            self->_fetchTimer.paused = NO;
        };
    });
}

#pragma mark - Metal

- (void)setupDrawingLoop
{
    id<MTLDevice> device = MTLCreateSystemDefaultDevice();
    self->_renderer = [[YSVLCMetalRenderer alloc] initWithDevice:device];
    self->_planeModel = [[YSVLCMetalPlaneModel alloc] initWithDevice:device];
    self->_projection1 = [[YSVLCMetalProjection alloc] initWithDevice:device];
    self->_projection2 = [[YSVLCMetalProjection alloc] initWithDevice:device];
    self->_sphereModel = [[YSVLCMetalSphereModel alloc] initWithDevice:device];
    self->_textureLoader = [[YSVLCMetalTextureLoader alloc] initWithDevice:device];
    self->_pipelinePool = [[YSVLCMetalRenderPipelinePool alloc] initWithDevice:device];
    self->_metalView = [[MTKView alloc] initWithFrame:CGRectZero device:device];
    self->_metalView.preferredFramesPerSecond = self->_preferredFramesPerSecond;
    self->_metalView.translatesAutoresizingMaskIntoConstraints = NO;
    self->_metalView.colorPixelFormat = MTLPixelFormatBGRA8Unorm;
    self->_metalView.delegate = self;
    YSVLCWeakify(self)
    self->_fetchTimer = [[YSVLCRenderTimer alloc] initWithHandler:^{
        YSVLCStrongify(self)
        [self fetchTimerHandler];
    }];
    [self updateMetalView];
    [self updateTimeInterval];
}

- (void)destoryDrawingLoop
{
    [self->_fetchTimer stop];
    self->_fetchTimer = nil;
    [self->_metalView removeFromSuperview];
    self->_metalView = nil;
    self->_renderer = nil;
    self->_planeModel = nil;
    self->_sphereModel = nil;
    self->_projection1 = nil;
    self->_projection2 = nil;
    self->_pipelinePool = nil;
    self->_textureLoader = nil;
}

- (void)setView:(YSVLCPLFView *)view
{
    if (self->_view != view) {
        self->_view = view;
        [self updateMetalView];
        [self updateTimeInterval];
    }
}

- (void)setPreferredFramesPerSecond:(NSInteger)preferredFramesPerSecond
{
    if (self->_preferredFramesPerSecond != preferredFramesPerSecond) {
        self->_preferredFramesPerSecond = preferredFramesPerSecond;
        [self updateTimeInterval];
    }
}

- (void)setDisplayMode:(YSVLCDisplayMode)displayMode
{
    if (self->_displayMode != displayMode) {
        self->_displayMode = displayMode;
        YSVLCLockCondEXE10(self->_lock, ^BOOL {
            return
            self->_displayMode != YSVLCDisplayModePlane &&
            (self->_flags.state == YSVLCRenderableStateRendering ||
             self->_flags.state == YSVLCRenderableStatePaused ||
             self->_flags.state == YSVLCRenderableStateFinished);
        }, ^YSVLCBlock{
            return ^{
                self->_metalView.paused = NO;
                self->_fetchTimer.paused = NO;
            };
        });
    }
}

- (void)updateMetalView
{
    if (self->_view &&
        self->_metalView &&
        self->_metalView.superview != self->_view) {
        YSVLCPLFViewInsertSubview(self->_view, self->_metalView, 0);
        self->_metalView.frame = self->_view.frame;
        self->_metalView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
//        NSLayoutConstraint *c1 = [NSLayoutConstraint constraintWithItem:self->_metalView
//                                                              attribute:NSLayoutAttributeTop
//                                                              relatedBy:NSLayoutRelationEqual
//                                                                 toItem:self->_view
//                                                              attribute:NSLayoutAttributeTop
//                                                             multiplier:1.0
//                                                               constant:0.0];
//        NSLayoutConstraint *c2 = [NSLayoutConstraint constraintWithItem:self->_metalView
//                                                              attribute:NSLayoutAttributeLeft
//                                                              relatedBy:NSLayoutRelationEqual
//                                                                 toItem:self->_view
//                                                              attribute:NSLayoutAttributeLeft
//                                                             multiplier:1.0
//                                                               constant:0.0];
//        NSLayoutConstraint *c3 = [NSLayoutConstraint constraintWithItem:self->_metalView
//                                                              attribute:NSLayoutAttributeBottom
//                                                              relatedBy:NSLayoutRelationEqual
//                                                                 toItem:self->_view
//                                                              attribute:NSLayoutAttributeBottom
//                                                             multiplier:1.0
//                                                               constant:0.0];
//        NSLayoutConstraint *c4 = [NSLayoutConstraint constraintWithItem:self->_metalView
//                                                              attribute:NSLayoutAttributeRight
//                                                              relatedBy:NSLayoutRelationEqual
//                                                                 toItem:self->_view
//                                                              attribute:NSLayoutAttributeRight
//                                                             multiplier:1.0
//                                                               constant:0.0];
//        [self->_view addConstraints:@[c1, c2, c3, c4]];
    } else {
        [self->_metalView removeFromSuperview];
    }
}

- (void)updateTimeInterval
{
    self->_fetchTimer.timeInterval = 0.5 / self->_preferredFramesPerSecond;
    if (self->_view &&
        self->_view == self->_metalView.superview) {
        self->_metalView.preferredFramesPerSecond = self->_preferredFramesPerSecond;
    } else {
        self->_metalView.preferredFramesPerSecond = 1;
    }
}

- (void)resetVRSensor
{
    if (self->_displayMode == YSVLCDisplayModeVR || self->_displayMode == YSVLCDisplayModeVRBox) {
        [self->_matrixMaker resetVRSensor];
    }
}

@end
