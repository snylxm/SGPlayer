//
//  YSVLCObjectPool.m
//  YSVLCPlayer
//
//  Created by Single on 2018/1/22.
//  Copyright © 2018年 single. All rights reserved.
//

#import "YSVLCObjectPool.h"

@interface YSVLCObjectPool ()

@property (nonatomic, strong, readonly) NSLock *lock;
@property (nonatomic, strong, readonly) NSMutableDictionary<NSString *, NSMutableSet<id<YSVLCData>> *> *pool;

@end

@implementation YSVLCObjectPool

+ (instancetype)sharedPool
{
    static YSVLCObjectPool *obj = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        obj = [[YSVLCObjectPool alloc] init];
    });
    return obj;
}

- (instancetype)init
{
    if (self = [super init]) {
        self->_lock = [[NSLock alloc] init];
        self->_pool = [NSMutableDictionary dictionary];
    }
    return self;
}

- (id<YSVLCData>)objectWithClass:(Class)class reuseName:(NSString *)reuseName
{
    [self->_lock lock];
    NSMutableSet <id<YSVLCData>> *set = [self->_pool objectForKey:reuseName];
    if (!set) {
        set = [NSMutableSet set];
        [self->_pool setObject:set forKey:reuseName];
    }
    id<YSVLCData> object = set.anyObject;
    if (object) {
        [set removeObject:object];
    } else {
        object = [[class alloc] init];
    }
    [object lock];
    object.reuseName = reuseName;
    [self->_lock unlock];
    return object;
}

- (void)comeback:(id<YSVLCData>)object
{
    [self->_lock lock];
    NSMutableSet <id<YSVLCData>> *set = [self->_pool objectForKey:object.reuseName];
    if (![set containsObject:object]) {
        [set addObject:object];
        [object clear];
    }
    [self->_lock unlock];
}

- (void)flush
{
    [self->_lock lock];
    [self->_pool removeAllObjects];
    [self->_lock unlock];
}

@end
