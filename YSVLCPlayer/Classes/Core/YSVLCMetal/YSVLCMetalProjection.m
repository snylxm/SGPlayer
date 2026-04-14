//
//  YSVLCMetalProjection.m
//  YSVLCPlayer
//
//  Created by Single on 2019/6/28.
//  Copyright © 2019 single. All rights reserved.
//

#import "YSVLCMetalProjection.h"
#import "YSVLCMetalTypes.h"

@implementation YSVLCMetalProjection

- (instancetype)initWithDevice:(id<MTLDevice>)device
{
    if (self = [super init]) {
        self.device = device;
        self.matrixBuffer = [device newBufferWithLength:sizeof(YSVLCMetalMatrix) options:MTLResourceStorageModeShared];
    }
    return self;
}

- (void)setMatrix:(GLKMatrix4)matrix
{
    self->_matrix = matrix;
    ((YSVLCMetalMatrix *)self.matrixBuffer.contents)->mvp = YSVLCMatrixFloat4x4FromGLKMatrix4(matrix);
}

static matrix_float4x4 YSVLCMatrixFloat4x4FromGLKMatrix4(GLKMatrix4 matrix)
{
    return (matrix_float4x4){{
        {matrix.m00, matrix.m01, matrix.m02, matrix.m03},
        {matrix.m10, matrix.m11, matrix.m12, matrix.m13},
        {matrix.m20, matrix.m21, matrix.m22, matrix.m23},
        {matrix.m30, matrix.m31, matrix.m32, matrix.m33}}};
}

@end
