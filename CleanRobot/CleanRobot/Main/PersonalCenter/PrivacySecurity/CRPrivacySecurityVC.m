//
//  CRPrivacySecurityVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/27.
//

#import "CRPrivacySecurityVC.h"
#import "CRPrivacySecurityDetailVC.h"
#import "CRCommonViews.h"
#import "CRNoIconItemCellView.h"
@interface CRPrivacySecurityVC ()
@property(nonatomic, strong)NSArray *mData1;
@property(nonatomic, strong)NSArray *mData2;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, CRNoIconItemCellView *> *cellViewDict;
@property (nonatomic, strong) UIView *itemContainerView;
@property(nonatomic, strong)UISwitch *permissionSwitchBtn;

@end

@implementation CRPrivacySecurityVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"privacySecurity"];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIScrollView *scrollView = [[UIScrollView alloc] init];
    scrollView.showsVerticalScrollIndicator = NO;
    [self.view addSubview:scrollView];
    
    [scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    UIView *contentView = [[UIView alloc] init];
    [scrollView addSubview:contentView];
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(scrollView);
        make.width.equalTo(scrollView);
    }];
    
    UILabel *legalInformationTitleLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"legalInformation"] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize16)];
    
    [contentView addSubview:legalInformationTitleLabel];
    [legalInformationTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(contentView).offset(12);
        make.height.offset(24);
    }];
    
    UIView *legalInformationView = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
    [contentView addSubview:legalInformationView];
    [legalInformationView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(legalInformationTitleLabel.mas_bottom).offset(8);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(194);
    }];
    
    CGFloat y = 0;
    for (int i = 0; i<self.mData1.count; i++) {
        NSDictionary *item = self.mData1[i];
        NSArray *sItems = item[@"items"];
        if (i>0) {
            NSDictionary *pitem = self.mData1[i-1];
            NSArray *psItems = pitem[@"items"];
            y += 64*psItems.count;
        }
        for (int j=0; j<sItems.count; j++) {
            NSDictionary *sitem = sItems[j];
            NSNumber *isShowLine = sitem[@"isShowLine"];
            NSInteger tag = [sitem[@"tag"] integerValue];
            CRNoIconItemCellView *sView = [[CRNoIconItemCellView alloc] initWithFrame:CGRectMake(0, 64*j, Screen_W-40, 64) isShowLine:[isShowLine isEqual:@1]];
            sView.tag = tag;
            [sView configViewWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:sitem[@"title"]] subTitle:sitem[@"subTitle"]];
            [legalInformationView addSubview:sView];
            sView.userInteractionEnabled = YES;
            [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
        }
    }
    
    
    UILabel *systemPermissionsTitleLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"systemPermissions"] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize16)];
    
    [contentView addSubview:systemPermissionsTitleLabel];
    [systemPermissionsTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(legalInformationView.mas_bottom).offset(12);
        make.height.offset(24);
    }];
    
    self.itemContainerView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.itemContainerView];
    [self.itemContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(systemPermissionsTitleLabel.mas_bottom).offset(8);
        make.height.offset(259);
    }];
    
    [self rebuildItemViews];
    
    UILabel *servicePermissionsTitleLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"servicePermissions"] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize16)];
    
    [contentView addSubview:servicePermissionsTitleLabel];
    [servicePermissionsTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(self.itemContainerView.mas_bottom).offset(12);
        make.height.offset(24);
    }];
    
    UIView *servicePermissionsSettingView = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
    
    UILabel *servicePermissionsItemTitleLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"retrievingDeviceLogs"] textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    
    [contentView addSubview:servicePermissionsSettingView];
    [servicePermissionsSettingView addSubview:servicePermissionsItemTitleLabel];
    [servicePermissionsSettingView addSubview:self.permissionSwitchBtn];
    
    [servicePermissionsSettingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(servicePermissionsTitleLabel.mas_bottom).offset(8);
        make.bottom.equalTo(contentView).offset(-20);
        make.height.offset(64);
    }];
    
    [self.permissionSwitchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(servicePermissionsSettingView).offset(-16);
        make.centerY.equalTo(servicePermissionsSettingView);
        make.height.offset(24);
        make.width.offset(60);
    }];
    
    [servicePermissionsItemTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(servicePermissionsSettingView).offset(16);
        make.right.equalTo(self.permissionSwitchBtn.mas_left).offset(-10);
        make.centerY.equalTo(servicePermissionsSettingView);
    }];
    
}

- (void)rebuildItemViews
{
    // 清空原有视图和字典，避免重复
    [self.itemContainerView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [self.cellViewDict removeAllObjects];
    
    CGFloat y = self.itemContainerView.y;
    for (int i = 0; i<self.mData2.count; i++) {
        NSDictionary *item = self.mData2[i];
        NSArray *sItems = item[@"items"];
        UIView *view = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
        if (i>0) {
            NSDictionary *pitem = self.mData2[i-1];
            NSArray *psItems = pitem[@"items"];
            y += 64*psItems.count;
        }
        view.frame = CGRectMake(0, 12*i + y, Screen_W-40, sItems.count*64);
        for (int j=0; j<sItems.count; j++) {
            NSDictionary *sitem = sItems[j];
            NSNumber *isShowLine = sitem[@"isShowLine"];
            NSInteger tag = [sitem[@"tag"] integerValue];
            CRNoIconItemCellView *sView = [[CRNoIconItemCellView alloc] initWithFrame:CGRectMake(0, 64*j, view.width, 64) isShowLine:[isShowLine isEqual:@1]];
            sView.tag = tag;
            [sView configViewWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:sitem[@"title"]] subTitle:sitem[@"subTitle"]];
            [view addSubview:sView];
            sView.userInteractionEnabled = YES;
            [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
            self.cellViewDict[@(tag)] = sView;
        }
        [self.itemContainerView addSubview:view];
    }
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{
    if(sender.view.tag == 1000 || sender.view.tag == 1001 || sender.view.tag == 1002) {
        CRPrivacySecurityDetailVC *vc = [CRPrivacySecurityDetailVC new];
        vc.tag = sender.view.tag;
        [self.navigationController pushViewController:vc animated:YES];
    }else if (sender.view.tag == 1003 || sender.view.tag == 1004 || sender.view.tag == 1005 || sender.view.tag == 1006) {
        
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
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods
/// 刷新指定tag的cell视图
- (void)refreshCellViewWithTag:(NSInteger)targetTag title:(NSString*)title subTitle:(NSString*)subTitle
{
    
    CRNoIconItemCellView *cellView = self.cellViewDict[@(targetTag)];
    if (!cellView) {
        [self rebuildItemViews];
        return;
    }
    
    [cellView configViewWithTitle:title subTitle:subTitle];
    
}

#pragma mark - Setters


#pragma mark - Getters
- (NSArray*)mData1
{
    if (!_mData1) {
        _mData1 = [[NSArray alloc] initWithObjects:@{
            @"items": @[
                @{
                    @"icon": @"",
                    @"title": @"userAgreement",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1000
                },
                @{
                    @"icon": @"",
                    @"title": @"privacyNotice",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1001
                },
                @{
                    @"icon": @"",
                    @"title": @"userExperienceProgram",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1002
                },
            ]
        }, nil];
    }
    return _mData1;
}

- (NSArray*)mData2
{
    if (!_mData2) {
        _mData2 = [[NSArray alloc] initWithObjects:@{
            @"items": @[
                @{
                    @"icon": @"",
                    @"title": @"systemPermissions",
                    @"subTitle": @"Enabled",
                    @"isShowLine": @1,
                    @"tag": @1003
                },
                @{
                    @"icon": @"",
                    @"title": @"bluetooth",
                    @"subTitle": @"Enabled",
                    @"isShowLine": @1,
                    @"tag": @1004
                },
                @{
                    @"icon": @"",
                    @"title": @"accessPhotos",
                    @"subTitle": @"Enabled",
                    @"isShowLine": @0,
                    @"tag": @1005
                },
                @{
                    @"icon": @"",
                    @"title": @"accessCamera",
                    @"subTitle": @"Enabled",
                    @"isShowLine": @0,
                    @"tag": @1006
                }
            ]
        }, nil];
    }
    return _mData2;
}

- (UISwitch*)permissionSwitchBtn
{
    if (!_permissionSwitchBtn) {
        _permissionSwitchBtn = [[UISwitch alloc] initWithFrame:CGRectZero];
        _permissionSwitchBtn.onTintColor = Color_Theme_3C411A;
        _permissionSwitchBtn.thumbTintColor = Color_Theme_131F27_10;
    }
    return _permissionSwitchBtn;
}

@end
