//
//  CRAccountManagementVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/26.
//

#import "CRAccountManagementVC.h"
#import "CRRegionVC.h"
#import "CRChangeEmailVC.h"
#import "CRChangePasswordVC.h"
#import "CRCommonViews.h"
#import "CRNoIconItemCellView.h"
#import "WPKeyWindowManager.h"
#import "CRUserApiManager.h"
#import "CRUserInfoModel.h"

@interface CRAccountManagementVC ()<CRRegionVCDelegate>
{
    NSString *_region;
    NSInteger _regionId;
}
@property(nonatomic, strong)NSMutableArray *mData;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, CRNoIconItemCellView *> *cellViewDict;
@property (nonatomic, strong) UIView *itemContainerView;
@end

@implementation CRAccountManagementVC

#pragma mark - Life Cycle
- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"accountManagement"];
    _regionId = self.model.CountryID;
    self.cellViewDict = [NSMutableDictionary dictionary];
    [self setSubView];
}

#pragma mark - Layout SubViews
- (void)setSubView
{
    // 初始化容器视图
    self.itemContainerView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.itemContainerView];
    [self.itemContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.height.offset(292);
    }];
    
    [self rebuildItemViews];
    
    // 退出按钮
    UIButton *confirmBtn = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"logOut"] titleColor:Color_Theme_131F27 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_White radius:34.f borderWidth:1.f borderColor:Color_Theme_131F27_4];
    [confirmBtn addTarget:self action:@selector(logoutClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:confirmBtn];
    [confirmBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(68);
        make.left.right.equalTo(self.view).inset(20);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
}

- (void)rebuildItemViews
{
    // 清空原有视图和字典，避免重复
    [self.itemContainerView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [self.cellViewDict removeAllObjects];
    
    CGFloat y = 0;
    for (int i = 0; i<self.mData.count; i++) {
        NSDictionary *item = self.mData[i];
        NSArray *sItems = item[@"items"];
        
        UIView *view = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
        if (i>0) {
            NSDictionary *pitem = self.mData[i-1];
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
            [sView configViewWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:sitem[@"title"]] subTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:sitem[@"subTitle"]]];
            [view addSubview:sView];
            sView.userInteractionEnabled = YES;
            [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
            
            // 保存到字典，方便后续刷新
            self.cellViewDict[@(tag)] = sView;
        }
        [self.itemContainerView addSubview:view];
    }
}

#pragma mark - Custom Delegate
#pragma CRRegionVCDelegate
- (void)crRegionVCDelegateWithRegion:(NSString *)region regionId:(NSInteger)regionId
{
    _region = region;
    _regionId = regionId;
    
    [self refreshCellViewWithTag:1000 title:[[WPLanguageUtil sharedManager]localizedStringForKey:@"country/Region"] subTitle:region];
    
    [self updateUserInfo];
}

#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{
    if (sender.view.tag == 1003) {
        [WPAlertView alertWithTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"accountCancellation"]
                            message: [[WPLanguageUtil sharedManager] localizedStringForKey:@"accountCancellationTip"]
                 primaryButtonTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"confirm"]
               secondaryButtonTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"cancel"]
                    primaryAction:^{
            [self deleteAccount];
        } secondaryAction:^{
        }];
    }else if(sender.view.tag == 1000) {
        CRRegionVC *vc = [CRRegionVC new];
        vc.titleKey = @"changeCountryRegion";
        vc.selRegionId = self.model.CountryID;
        vc.delegate = self;
        [self.navigationController pushViewController:vc animated:YES];
    }else if(sender.view.tag == 1001) {
        CRChangeEmailVC *vc = [CRChangeEmailVC new];
        vc.email = self.model.Email;
        vc.nickName = self.model.NiciName;
        vc.regionId = self.model.CountryID;
        vc.avatar = self.model.HeadImage;
        [self.navigationController pushViewController:vc animated:YES];
    }else if(sender.view.tag == 1002) {
        CRChangePasswordVC *vc = [CRChangePasswordVC new];
        vc.email = self.model.Email;
        vc.regionId = self.model.CountryID;
        [self.navigationController pushViewController:vc animated:YES];
    }
}

- (void)logoutClick
{
    [WPAlertView alertWithTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"sureLogOut"]
                        message:@""
             primaryButtonTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"logOut"]
           secondaryButtonTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"cancel"]
                primaryAction:^{
        [self logoutAccount];
    } secondaryAction:^{
    }];
}

#pragma mark - Network Requests
- (void)updateUserInfo
{
    NSDictionary *params = @{
        @"Email": self.model.Email,
        @"Name": self.model.NiciName,
        @"CountryID": @(_regionId),
        @"HeadImage": self.model.HeadImage
      };
    
    [CRUserApiManager doUpdateUserInfoWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            [MBProgressHUD showTips: [[WPLanguageUtil sharedManager] localizedStringForKey:@"updateSuccess"]];
        }
    }];
}

- (void)deleteAccount
{
    [CRUserApiManager doGetAccountDeletionWithResult:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            WPSetUserDefaults(@"", WP_Account);
            [self logoutAccount];
        }
    }];
}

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



- (void)logoutAccount
{
    WPSetUserDefaults(@"", WP_Token);
    WPSetUserDefaults(@"", WP_Token_Type);
    WPSetUserDefaults(@"", WP_Expires);
    [[WPKeyWindowManager sharedWindow] showAccountSureView];
}

#pragma mark - Getters
- (NSMutableArray*)mData
{
    if (!_mData) {
        _mData = [NSMutableArray array];
        [_mData addObjectsFromArray:@[@{
            @"items": @[
                @{
                    @"title": @"country/Region",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1000
                },
            ]
        },@{
            @"items": @[
                @{
                    @"title": @"email",
                    @"subTitle": self.model.Email,
                    @"isShowLine": @1,
                    @"tag": @1001
                },
                @{
                    @"title": @"password",
                    @"subTitle": @"changePassword",
                    @"isShowLine": @0,
                    @"tag": @1002
                },
            ]
        },@{
            @"items": @[
                @{
                    @"title": @"accountCancellation",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1003
                },
            ]
        }]];
    }
    return _mData;
}

@end
