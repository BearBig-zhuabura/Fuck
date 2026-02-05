//
//  CRAccountManagementVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/26.
//

#import "CRAccountManagementVC.h"
#import "CRCommonViews.h"
#import "CRNoIconItemCellView.h"
#import "WPKeyWindowManager.h"
#import "CRUserApiManager.h"
@interface CRAccountManagementVC ()
@property(nonatomic, strong)NSArray *mData;
@end

@implementation CRAccountManagementVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = @"Account Management";
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIView *itemView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:itemView];
    [itemView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.height.offset(292);
    }];
    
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
            CRNoIconItemCellView *sView = [[CRNoIconItemCellView alloc] initWithFrame:CGRectMake(0, 64*j, view.width, 64) isShowLine:[isShowLine isEqual:@1]];
            sView.tag = [sitem[@"tag"] integerValue];
            [sView configViewWithTitle:sitem[@"title"] subTitle:sitem[@"subTitle"]];
            [view addSubview:sView];
            sView.userInteractionEnabled = YES;
            [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
        }
        [itemView addSubview:view];
    }
    
    UIButton *confirmBtn = [CRCommonViews createOpButtonWithTitle:NSLocalizedString(@"logOut", nil) titleColor:Color_Theme_131F27 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_White radius:34.f borderWidth:1.f borderColor:Color_Theme_131F27_4];
    [confirmBtn addTarget:self action:@selector(logoutClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:confirmBtn];
    [confirmBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(68);
        make.left.right.equalTo(self.view).inset(20);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{
    if (sender.view.tag == 1003) {
        [UIAlertController wp_alertAviewWithTarget:self andAlertTitle:@"Account Cancellation" andMessage:@"Dear user,If you confirm this request, your account will be deactivated in 7days, and your personal date will be deleted. To retract the cancellation, simply log back into the App before the deadline to cancel the process. Are you sure you want to proceed?" andDefaultActionTitle:NSLocalizedString(@"confirm", nil) dHandler:^(UIAlertAction * _Nonnull action) {
            [self deleteAccount];
        } andCancelActionTitle:NSLocalizedString(@"cancel", nil) cHandler:^(UIAlertAction * _Nonnull action) {
            
        } completion:^{
            
        }];
    }
}

- (void)logoutClick
{
    [UIAlertController wp_alertAviewWithTarget:self andAlertTitle:@"Are you sure you want to log out?" andMessage:@"" andDefaultActionTitle:NSLocalizedString(@"logOut", nil) dHandler:^(UIAlertAction * _Nonnull action) {
        [self logoutAccount];
    } andCancelActionTitle:NSLocalizedString(@"cancel", nil) cHandler:^(UIAlertAction * _Nonnull action) {
        
    } completion:^{
        
    }];
}

#pragma mark - Network Requests
- (void)deleteAccount
{
    [CRUserApiManager doGetAccountDeletionWithResult:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            [MBProgressHUD showTips:@""];
            WPSetUserDefaults(@"", WP_Account);
            [self logoutAccount];
        }
    }];
}

#pragma mark - Public Methods


#pragma mark - Private Methods
- (void)logoutAccount
{
    WPSetUserDefaults(@"", WP_Token);
    WPSetUserDefaults(@"", WP_Token_Type);
    WPSetUserDefaults(@"", WP_Expires);
    [[WPKeyWindowManager sharedWindow] showAccountSureView];
}

#pragma mark - Setters


#pragma mark - Getters
- (NSArray*)mData
{
    if (!_mData) {
        _mData = [[NSArray alloc] initWithObjects:@{
            @"items": @[
                @{
                    @"title": @"Country/Region",
                    @"subTitle": @"United States",
                    @"isShowLine": @0,
                    @"tag": @1000
                },
            ]
        },@{
            @"items": @[
                @{
                    @"title": @"Email",
                    @"subTitle": @"zhaizihan@me.com",
                    @"isShowLine": @1,
                    @"tag": @1001
                },
                @{
                    @"title": @"Password",
                    @"subTitle": @"Change Password",
                    @"isShowLine": @0,
                    @"tag": @1002
                },
            ]
        },@{
            @"items": @[
                @{
                    @"title": @"Account Cancellation",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1003
                },
            ]
        }, nil];
    }
    return _mData;
}

@end
