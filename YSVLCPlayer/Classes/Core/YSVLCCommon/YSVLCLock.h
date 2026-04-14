//
//  YSVLCLock.h
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/29.
//  Copyright © 2018 single. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YSVLCDefines.h"

BOOL YSVLCLockEXE00(id<NSLocking> locking, void (^run)(void));
BOOL YSVLCLockEXE10(id<NSLocking> locking, YSVLCBlock (^run)(void));
BOOL YSVLCLockEXE11(id<NSLocking> locking, YSVLCBlock (^run)(void), BOOL (^finish)(YSVLCBlock block));

BOOL YSVLCLockCondEXE00(id<NSLocking> locking, BOOL (^verify)(void), void (^run)(void));
BOOL YSVLCLockCondEXE10(id<NSLocking> locking, BOOL (^verify)(void), YSVLCBlock (^run)(void));
BOOL YSVLCLockCondEXE11(id<NSLocking> locking, BOOL (^verify)(void), YSVLCBlock (^run)(void), BOOL (^finish)(YSVLCBlock block));
