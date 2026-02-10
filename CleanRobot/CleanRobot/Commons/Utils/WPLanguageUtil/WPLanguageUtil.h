//
//  WPLanguageUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/10.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
// 语言切换通知名称
static NSString *const kAppLanguageDidChangeNotification = @"kAppLanguageDidChangeNotification";
@interface WPLanguageUtil : NSObject

// 单例方法
+ (instancetype)sharedManager;

// 支持的语言列表（根据你的项目调整，例如：简体中文、英文）
@property (nonatomic, strong, readonly) NSArray<NSString *> *supportedLanguages;

// 当前选中的语言（读写，设置时会触发通知）
@property (nonatomic, copy) NSString *currentLanguage;

// 读取本地化字符串（替代系统的NSLocalizedString）
- (NSString *)localizedStringForKey:(NSString *)key comment:(NSString *)comment;
@end

NS_ASSUME_NONNULL_END
