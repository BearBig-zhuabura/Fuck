//
//  BaseConfig.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#ifndef BaseConfig_h
#define BaseConfig_h


//是否为空  nil  null
#define WPNotNilAndNull(_ref)  (((_ref) != nil) && (![(_ref) isEqual:[NSNull null]]))
#define WPIsNilOrNull(_ref)    (((_ref) == nil) || ([(_ref) isEqual:[NSNull null]]))
//字符串是否为空
#define WPStrIsNotEmpty(_ref)     (((_ref) != nil) && (![(_ref) isEqual:[NSNull null]]) && (![(_ref)isEqualToString:@""]))
//数组是否为空
#define WPArrIsNotEmpty(_ref) (((_ref) != nil) && (![(_ref) isEqual:[NSNull null]]) && ([(_ref) count] > 0))
//字典是否包含某个key
#define WPDicSafeValue(_dic,_key) ([[_dic allKeys]containsObject:_key] ? [_dic objectForKey:_key] : nil)

//弱引用/强引用
#define WPWeakSelf(type)  __weak typeof(type) weak##type = type
#define WPStrongSelf(type)  __strong typeof(type) strong##type = weak##type;

//字符拼接
#define WPStringConnect(a,b)  [NSString stringWithFormat:@"%@%@",a,b]


#define WPLogCurrentTime() \
({ \
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init]; \
    formatter.dateFormat = @"yyyy-MM-dd HH:mm:ss"; \
    formatter.locale = [NSLocale currentLocale]; \
    formatter.timeZone = [NSTimeZone systemTimeZone]; \
    [[formatter stringFromDate:[NSDate date]] UTF8String]; \
})

//输出日志
#ifdef DEBUG
#define WPLog(FORMAT, ...) fprintf(stderr,"File:%s Line%d Time:%s Log: %s\n",[[[NSString stringWithUTF8String:__FILE__] lastPathComponent] UTF8String], __LINE__, WPLogCurrentTime(), [[NSString stringWithFormat:FORMAT, ##__VA_ARGS__] UTF8String]);
#else
#define WPLog(FORMAT, ...)
#endif

#endif /* BaseConfig_h */
