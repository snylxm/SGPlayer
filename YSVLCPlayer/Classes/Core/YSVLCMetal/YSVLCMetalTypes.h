//
//  YSVLCMetalTypes.h
//  MetalTest
//
//  Created by Single on 2019/6/21.
//  Copyright © 2019 Single. All rights reserved.
//

#ifndef YSVLCMetalTypes_h
#define YSVLCMetalTypes_h

#include <simd/simd.h>

typedef struct {
    vector_float4 position;
    vector_float2 texCoord;
} YSVLCMetalVertex;

typedef struct {
    matrix_float4x4 mvp;
} YSVLCMetalMatrix;

#endif /* YSVLCMetalTypes_h */
