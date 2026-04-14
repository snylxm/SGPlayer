//
//  YSVLCMacro.h
//  YSVLCPlayer
//
//  Created by Single on 16/6/29.
//  Copyright © 2016年 single. All rights reserved.
//

#ifndef YSVLCMacro_h
#define YSVLCMacro_h

#import <Foundation/Foundation.h>

#define YSVLCWeakify(obj) __weak typeof(obj) weak_obj = obj;
#define YSVLCStrongify(obj) __strong typeof(weak_obj) obj = weak_obj;

#ifdef DEBUG
#define YSVLCPlayerLog(...) NSLog(__VA_ARGS__)
#else
#define YSVLCPlayerLog(...)
#endif

#define YSVLCGet0Map(ret, name0, obj) - (ret)name0 {return obj.name0;}
#define YSVLCGet1Map(ret, name0, t0, obj) - (ret)name0:(t0)n0 {return [obj name0:n0];}
#define YSVLCGet00Map(ret, name0, name00, obj) - (ret)name0 {return obj.name00;}
#define YSVLCGet11Map(ret, name0, name00, t0, obj) - (ret)name0:(t0)n0 {return [obj name00:n0];}

#define YSVLCSet1Map(ret, name0, t0, obj) - (ret)name0:(t0)n0 {[obj name0:n0];}
#define YSVLCSet2Map(ret, name0, t0, name1, t1, obj) - (ret)name0:(t0)n0 name1:(t1)n1 {[obj name0:n0 name1:n1];}
#define YSVLCSet11Map(ret, name0, name00, t0, obj) - (ret)name0:(t0)n0 {[obj name00:n0];}
#define YSVLCSet22Map(ret, name0, name00, t0, name1, name11, t1, obj) - (ret)name0:(t0)n0 name1:(t1)n1 {[obj name00:n0 name11:n1];}

#endif
