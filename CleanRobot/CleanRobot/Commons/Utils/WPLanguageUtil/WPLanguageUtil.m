//
//  WPLanguageUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/10.
//

#import "WPLanguageUtil.h"

@interface WPLanguageUtil ()
// 保存语言的UserDefaults Key
@property (nonatomic, copy, readonly) NSString *languageKey;
@end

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
        // 初始化支持的语言列表（zh-Hans=简体中文，en=英文，fr=法语，可自行扩展）
        _supportedLanguages = @[@"en", @"fr"];
        _languageKey = @"AppSelectedLanguage";
    }
    return self;
}

#pragma mark - 当前语言（get/set）
- (NSString *)currentLanguage
{
    //优先读取用户手动设置的语言
    NSString *savedLang = [[NSUserDefaults standardUserDefaults] stringForKey:self.languageKey];
    if (savedLang && [self.supportedLanguages containsObject:savedLang]) {
        return savedLang;
    }
    
    //无用户设置时，读取系统首选语言
    NSString *systemLang = [[NSLocale preferredLanguages] firstObject] ?: @"en";
    for (NSString *lang in self.supportedLanguages) {
        if ([systemLang hasPrefix:lang]) {
            return lang;
        }
    }
    
    //默认返回en
    return @"en";
}

- (void)setCurrentLanguage:(NSString *)currentLanguage
{
    // 校验语言是否在支持列表中
    if (![self.supportedLanguages containsObject:currentLanguage]) {
        return;
    }
    
    // 保存到UserDefaults
    [[NSUserDefaults standardUserDefaults] setObject:currentLanguage forKey:self.languageKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    // 发送通知，通知所有页面刷新语言
    [[NSNotificationCenter defaultCenter] postNotificationName:kAppLanguageDidChangeNotification object:nil];
}

#pragma mark - 读取本地化字符串
- (NSString *)localizedStringForKey:(NSString *)key comment:(NSString *)comment
{
    //获取对应语言的lproj包路径
    NSString *bundlePath = [[NSBundle mainBundle] pathForResource:self.currentLanguage ofType:@"lproj"];
    NSBundle *langBundle = [NSBundle bundleWithPath:bundlePath];
    
    //优先读取自定义语言包，无则用系统默认
    if (langBundle) {
        return [langBundle localizedStringForKey:key value:comment table:nil];
    } else {
        return NSLocalizedString(key, comment);
    }
}

@end
