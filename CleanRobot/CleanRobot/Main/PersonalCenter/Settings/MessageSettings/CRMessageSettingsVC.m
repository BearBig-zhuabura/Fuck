//
//  CRMessageSettingsVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import "CRMessageSettingsVC.h"
#import <UserNotifications/UserNotifications.h>
#import "CRCommonViews.h"
@interface CRMessageSettingsVC ()
@property(nonatomic, strong)UIView *noEenableView;
@property(nonatomic, strong)UISwitch *permissionSwitchBtn;
@property(nonatomic, strong)UIView *enableView;
@property(nonatomic, strong)UISwitch *msgSwitchBtn;
@property(nonatomic, strong)UISwitch *systemSwitchBtn;
@property(nonatomic, strong)UISwitch *deviceSwitchBtn;
@end

@implementation CRMessageSettingsVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"notificationSetting"];
    [self setSubView];
//    [self getNotificationStatus];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    
    ///未授权了通知权限的页面
    self.noEenableView = [CRCommonViews createCircleViewWithBgColor:Color_Clear radius:0];
    [self.view addSubview:self.noEenableView];
    
    [self.noEenableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.height.offset(160);
    }];
    
    UIView *settingView = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
    UILabel *titleLabel = [CRCommonViews createTitleLabelWithText: [[WPLanguageUtil sharedManager]localizedStringForKey:@"notificationPermission"] textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    
    UILabel *descLabel = [CRCommonViews createDescLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"notificationPermissionTip"] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize12)];
    descLabel.textAlignment = NSTextAlignmentCenter;
    
    [self.noEenableView addSubview:settingView];
    [settingView addSubview:titleLabel];
    [settingView addSubview:self.systemSwitchBtn];
    [self.noEenableView addSubview:descLabel];
    
    [settingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(64);
        make.left.right.top.equalTo(self.noEenableView);
    }];
    
    [self.systemSwitchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(settingView).offset(-16);
        make.centerY.equalTo(settingView);
        make.height.offset(24);
        make.width.offset(60);
    }];
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(settingView).offset(16);
        make.right.equalTo(self.systemSwitchBtn.mas_left).offset(-10);
        make.centerY.equalTo(settingView);
    }];
    
    [descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.noEenableView).inset(20);
        make.top.equalTo(settingView.mas_bottom).offset(10);
    }];
    
    self.noEenableView.hidden = YES;
    
    ///授权了通知权限的页面
    self.enableView = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
    [self.view addSubview:self.enableView];
    [self.enableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.height.offset(310);
    }];
    
    ///message setting
    UIView *msgSettingView = [CRCommonViews createCircleViewWithBgColor:Color_Clear radius:16.f];
    [self.enableView addSubview:msgSettingView];
    
    UILabel *msgTitleLabel = [CRCommonViews createTitleLabelWithText: [[WPLanguageUtil sharedManager]localizedStringForKey:@"messageSetting"] textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    
    [self.enableView addSubview:msgSettingView];
    [msgSettingView addSubview:msgTitleLabel];
    [msgSettingView addSubview:self.msgSwitchBtn];
    
    [msgSettingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(64);
        make.left.right.top.equalTo(self.enableView);
    }];
    
    [self.msgSwitchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(msgSettingView).offset(-16);
        make.centerY.equalTo(msgSettingView);
        make.height.offset(24);
        make.width.offset(60);
    }];
    
    [msgTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(msgSettingView).offset(16);
        make.right.equalTo(self.systemSwitchBtn.mas_left).offset(-10);
        make.centerY.equalTo(msgSettingView);
    }];
    
    UIView *lineView1 = [CRCommonViews createLineViewWithBgColor:Color_Theme_131F27_4];
    [self.enableView addSubview:lineView1];
    [lineView1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(1);
        make.left.right.equalTo(self.enableView).inset(16);
        make.top.equalTo(msgSettingView.mas_bottom);
    }];
    
    ///system setting
    UIView *systemSettingView = [CRCommonViews createCircleViewWithBgColor:Color_Clear radius:16.f];
    [self.enableView addSubview:systemSettingView];
    
    UILabel *systemTitleLabel = [CRCommonViews createTitleLabelWithText: [[WPLanguageUtil sharedManager]localizedStringForKey:@"systemNotification"] textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    
    [self.enableView addSubview:systemSettingView];
    [systemSettingView addSubview:systemTitleLabel];
    [systemSettingView addSubview:self.systemSwitchBtn];
    
    [systemSettingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(64);
        make.left.right.equalTo(self.enableView);
        make.top.equalTo(lineView1.mas_bottom).offset(10);
    }];
    
    [self.systemSwitchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(systemSettingView).offset(-16);
        make.centerY.equalTo(systemSettingView);
        make.height.offset(24);
        make.width.offset(60);
    }];
    
    [systemTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(systemSettingView).offset(16);
        make.right.equalTo(self.systemSwitchBtn.mas_left).offset(-10);
        make.centerY.equalTo(systemSettingView);
    }];
    
    UILabel *systemDescLabel = [CRCommonViews createDescLabelWithText: [[WPLanguageUtil sharedManager]localizedStringForKey:@"systemNotificationTip"] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize12)];
    [self.enableView addSubview:systemDescLabel];
    [systemDescLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.enableView).inset(16);
        make.top.equalTo(systemSettingView.mas_bottom);
    }];
    
    UIView *lineView2 = [CRCommonViews createLineViewWithBgColor:Color_Theme_131F27_4];
    [self.enableView addSubview:lineView2];
    [lineView2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(1);
        make.left.right.equalTo(self.enableView).inset(16);
        make.top.equalTo(systemDescLabel.mas_bottom).offset(10);
    }];
    
    ///Devices Notification
    UIView *deviceSettingView = [CRCommonViews createCircleViewWithBgColor:Color_Clear radius:16.f];
    [self.enableView addSubview:deviceSettingView];
    
    UILabel *deviceTitleLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"devicesNotification"] textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    
    [self.enableView addSubview:deviceSettingView];
    [deviceSettingView addSubview:deviceTitleLabel];
    [deviceSettingView addSubview:self.deviceSwitchBtn];
    
    [deviceSettingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(64);
        make.left.right.equalTo(self.enableView);
        make.top.equalTo(lineView2.mas_bottom).offset(10);
    }];
    
    [self.deviceSwitchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(deviceSettingView).offset(-16);
        make.centerY.equalTo(deviceSettingView);
        make.height.offset(24);
        make.width.offset(60);
    }];
    
    [deviceTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(deviceSettingView).offset(16);
        make.right.equalTo(self.deviceSwitchBtn.mas_left).offset(-10);
        make.centerY.equalTo(deviceSettingView);
    }];
    
    UILabel *deviceDescLabel = [CRCommonViews createDescLabelWithText: [[WPLanguageUtil sharedManager]localizedStringForKey:@"devicesNotificationTip"] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize12)];
    [self.enableView addSubview:deviceDescLabel];
    [deviceDescLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.enableView).inset(16);
        make.top.equalTo(deviceSettingView.mas_bottom);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods

- (void)getNotificationStatus
{
    [self getNotificationAuthorizationStatusWithCompletion:^(BOOL isEnabled, NSString *statusDesc, NSInteger statusCode) {
        self.permissionSwitchBtn.enabled = isEnabled;
        if (!isEnabled) {
            [WPAlertView alertWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"notificationPermission"] message:[[WPLanguageUtil sharedManager]localizedStringForKey:@"notificationPermissionTip"] primaryButtonTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"setting"] secondaryButtonTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"cancel"] primaryAction:^{
                [self openNotificationSettings];
            } secondaryAction:^{
                
            }];
        }
    }];
}

/**
 获取当前App的通知权限开关状态
 @param completion 回调权限状态（BOOL：是否开启；NSString：状态描述；UNAuthorizationStatus/iOS10+）
 */
- (void)getNotificationAuthorizationStatusWithCompletion:(void (^)(BOOL isEnabled, NSString *statusDesc, NSInteger statusCode))completion
{
    UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
    [center getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings * _Nonnull settings) {
        // 主线程回调，避免UI操作异常
        dispatch_async(dispatch_get_main_queue(), ^{
            BOOL isEnabled = NO;
            NSString *statusDesc = @"";
            NSInteger statusCode = settings.authorizationStatus;
            
            switch (settings.authorizationStatus) {
                case UNAuthorizationStatusAuthorized:
                    // 已授权（开关开启）
                    isEnabled = YES;
                    statusDesc = @"通知权限已开启";
                    break;
                case UNAuthorizationStatusDenied:
                    // 已拒绝（开关关闭）
                    isEnabled = NO;
                    statusDesc = @"通知权限已关闭";
                    break;
                case UNAuthorizationStatusNotDetermined:
                    // 未请求权限
                    isEnabled = NO;
                    statusDesc = @"未请求通知权限";
                    break;
                case UNAuthorizationStatusProvisional:
                    // 临时授权（仅iOS 12+）
                    isEnabled = YES;
                    statusDesc = @"通知权限临时开启";
                    break;
                case UNAuthorizationStatusEphemeral:
                    // 临时授权（仅iOS 14+，用于App Clip）
                    isEnabled = YES;
                    statusDesc = @"通知权限临时开启（App Clip）";
                    break;
                default:
                    isEnabled = NO;
                    statusDesc = @"通知权限状态未知";
                    break;
            }
            
            if (completion) {
                completion(isEnabled, statusDesc, statusCode);
            }
        });
    }];
}

/**
 请求通知权限（如果未请求过）
 @param completion 回调是否授权成功
 */
- (void)requestNotificationAuthorizationWithCompletion:(void (^)(BOOL granted))completion
{
    UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
    // 请求通知权限（可按需添加sound/badge/alert）
    [center requestAuthorizationWithOptions:(UNAuthorizationOptionAlert | UNAuthorizationOptionSound | UNAuthorizationOptionBadge) completionHandler:^(BOOL granted, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) {
                completion(granted);
            }
        });
    }];
}

/**
 跳转到App的通知设置页面（用户关闭权限时引导开启）
 */
- (void)openNotificationSettings
{
    NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
    
    if ([[UIApplication sharedApplication] canOpenURL:settingsURL]) {
        [[UIApplication sharedApplication] openURL:settingsURL options:@{} completionHandler:^(BOOL success) {
            if (success) {
                WPLog(@"✅ 成功跳转到通知设置页面");
            } else {
                WPLog(@"❌ 跳转到通知设置页面失败");
            }
        }];
    }
}

#pragma mark - Setters


#pragma mark - Getters
- (UISwitch*)permissionSwitchBtn
{
    if (!_permissionSwitchBtn) {
        _permissionSwitchBtn = [[UISwitch alloc] initWithFrame:CGRectZero];
        _permissionSwitchBtn.onTintColor = Color_Theme_3C411A;
        _permissionSwitchBtn.thumbTintColor = Color_Theme_131F27_10;
    }
    return _permissionSwitchBtn;
}

- (UISwitch*)msgSwitchBtn
{
    if (!_msgSwitchBtn) {
        _msgSwitchBtn = [[UISwitch alloc] initWithFrame:CGRectZero];
        _msgSwitchBtn.onTintColor = Color_Theme_3C411A;
        _msgSwitchBtn.thumbTintColor = Color_Theme_131F27_10;
    }
    return _msgSwitchBtn;
}

- (UISwitch*)systemSwitchBtn
{
    if (!_systemSwitchBtn) {
        _systemSwitchBtn = [[UISwitch alloc] initWithFrame:CGRectZero];
        _systemSwitchBtn.onTintColor = Color_Theme_3C411A;
        _systemSwitchBtn.thumbTintColor = Color_Theme_131F27_10;
    }
    return _systemSwitchBtn;
}

- (UISwitch*)deviceSwitchBtn
{
    if (!_deviceSwitchBtn) {
        _deviceSwitchBtn = [[UISwitch alloc] initWithFrame:CGRectZero];
        _deviceSwitchBtn.onTintColor = Color_Theme_3C411A;
        _deviceSwitchBtn.thumbTintColor = Color_Theme_131F27_10;
    }
    return _deviceSwitchBtn;
}

@end
