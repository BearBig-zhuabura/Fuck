//
//  WPLanguageUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/10.
//

#import "WPLanguageUtil.h"

@implementation WPLanguageUtil
#pragma mark - 单例
+ (instancetype)sharedManager
{
    static WPLanguageUtil *manager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[self alloc] init];
    });
    return manager;
}

#pragma mark - 初始化
- (instancetype)init
{
    if (self = [super init]) {
        // 初始化支持的语言列表（zh-Hans=简体中文，en=英文，可自行扩展）
        _supportedLanguages = @[@{
            @"title": @"English",
            @"value": @"en"
        },
        @{
            @"title": @"Deutsch",
            @"value": @"Deutsch"
        },
        @{
            @"title": @"Español",
            @"value": @"Español"
        },
        @{
            @"title": @"Français",
            @"value": @"Français"
        },
        @{
            @"title": @"Italiano",
            @"value": @"Italiano"
        },
        @{
            @"title": @"Chinese",
            @"value": @"zh-Hans"
        },];
    }
    return self;
}

#pragma mark - 当前语言（get/set）
- (NSString *)currentLanguage
{
    //优先读取用户手动设置的语言
    NSString *savedLang = WPGetUserDefaults(WP_LanguageValue);
    if (WPStrIsNotEmpty(savedLang)) {
        return savedLang;
    }
    
    //无用户设置时，读取系统首选语言
    NSString *systemLang = [[NSLocale preferredLanguages] firstObject] ?: @"en";
    for (NSDictionary *dict in self.supportedLanguages) {
        if ([systemLang hasPrefix:dict[@"value"]]) {
            WPSetUserDefaults(dict[@"value"], WP_LanguageValue);
            WPSetUserDefaults(dict[@"title"], WP_Language);
            return dict[@"value"];
        }
    }
    
    //默认返回en
    WPSetUserDefaults(@"en", WP_LanguageValue);
    WPSetUserDefaults(@"English", WP_Language);
    return @"en";
}

- (void)setCurrentLanguage:(NSString *)currentLanguage
{
    NSString *languages = @"";
    for (NSDictionary *dict in self.supportedLanguages) {
        if ([currentLanguage isEqualToString:dict[@"value"]]) {
            languages = dict[@"title"];
            break;
        }
    }
    // 保存到UserDefaults
    WPSetUserDefaults(currentLanguage, WP_LanguageValue);
    WPSetUserDefaults(languages, WP_Language);
    
}

#pragma mark - 读取本地化字符串
- (NSString *)localizedStringForKey:(NSString *)key
{
    //获取对应语言的lproj包路径
    NSString *bundlePath = [[NSBundle mainBundle] pathForResource:self.currentLanguage ofType:@"lproj"];
    NSBundle *langBundle = [NSBundle bundleWithPath:bundlePath];
    
    //优先读取自定义语言包，无则用系统默认
    if (langBundle) {
        return [langBundle localizedStringForKey:key value:nil table:nil];
    } else {
        return NSLocalizedString(key, comment);
    }
}

@end
