//
//  YSVLCVRProjection.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/8/23.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GLKit/GLKit.h>
#import "YSVLCVRViewport.h"

@interface YSVLCVRProjection : NSObject

@property (nonatomic, strong) YSVLCVRViewport * viewport;

- (BOOL)ready;
- (BOOL)matrixWithAspect:(Float64)aspect matrix1:(GLKMatrix4 *)matrix1;
- (BOOL)matrixWithAspect:(Float64)aspect matrix1:(GLKMatrix4 *)matrix1 matrix2:(GLKMatrix4 *)matrix2;
- (void)resetVRSensor;

@end

