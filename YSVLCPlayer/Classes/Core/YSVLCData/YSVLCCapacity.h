//
//  YSVLCCapacity.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/25.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCTime.h"

typedef struct YSVLCCapacity {
    int size;
    int count;
    CMTime duration;
} YSVLCCapacity;

YSVLCCapacity YSVLCCapacityCreate(void);
YSVLCCapacity YSVLCCapacityAdd(YSVLCCapacity c1, YSVLCCapacity c2);
YSVLCCapacity YSVLCCapacityMinimum(YSVLCCapacity c1, YSVLCCapacity c2);
YSVLCCapacity YSVLCCapacityMaximum(YSVLCCapacity c1, YSVLCCapacity c2);

BOOL YSVLCCapacityIsEqual(YSVLCCapacity c1, YSVLCCapacity c2);
BOOL YSVLCCapacityIsEnough(YSVLCCapacity c1);
BOOL YSVLCCapacityIsEmpty(YSVLCCapacity c1);
