//
//  YSVLCLock.m
//  YSVLCPlayer iOS
//
//  Created by Single on 2018/10/29.
//  Copyright © 2018 single. All rights reserved.
//

#import "YSVLCLock.h"

BOOL YSVLCLockEXE00(id<NSLocking> locking, void (^run)(void))
{
    [locking lock];
    if (run) {
        run();
    }
    [locking unlock];
    return YES;
}

BOOL YSVLCLockEXE10(id<NSLocking> locking, YSVLCBlock (^run)(void))
{
    [locking lock];
    YSVLCBlock r = nil;
    if (run) {
        r = run();
    }
    [locking unlock];
    if (r) {
        r();
    }
    return YES;
}

BOOL YSVLCLockEXE11(id<NSLocking> locking, YSVLCBlock (^run)(void), BOOL (^finish)(YSVLCBlock block))
{
    [locking lock];
    YSVLCBlock r = nil;
    if (run) {
        r = run();
    }
    [locking unlock];
    if (finish) {
        return finish(r ? r : ^{});
    } else if (r) {
        r();
    }
    return YES;
}

BOOL YSVLCLockCondEXE00(id<NSLocking> locking, BOOL (^verify)(void), void (^run)(void))
{
    [locking lock];
    BOOL s = YES;
    if (verify) {
        s = verify();
    }
    if (!s) {
        [locking unlock];
        return NO;
    }
    if (run) {
        run();
    }
    [locking unlock];
    return YES;
}

BOOL YSVLCLockCondEXE10(id<NSLocking> locking, BOOL (^verify)(void), YSVLCBlock (^run)(void))
{
    [locking lock];
    BOOL s = YES;
    if (verify) {
        s = verify();
    }
    if (!s) {
        [locking unlock];
        return NO;
    }
    YSVLCBlock r = nil;
    if (run) {
        r = run();
    }
    [locking unlock];
    if (r) {
        r();
    }
    return YES;
}

BOOL YSVLCLockCondEXE11(id<NSLocking> locking, BOOL (^verify)(void), YSVLCBlock (^run)(void), BOOL (^finish)(YSVLCBlock block))
{
    [locking lock];
    BOOL s = YES;
    if (verify) {
        s = verify();
    }
    if (!s) {
        [locking unlock];
        return NO;
    }
    YSVLCBlock r = nil;
    if (run) {
        r = run();
    }
    [locking unlock];
    if (finish) {
        return finish(r ? r : ^{});
    } else if (r) {
        r();
    }
    return YES;
}
