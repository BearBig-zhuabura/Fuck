//
//  CRMeVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import "CRMeVC.h"
#import "CRUserInfoVC.h"
#import "CRMessageCenterVC.h"
#import "CRSupportVC.h"
#import "CRAccountManagementVC.h"
#import "CRSettingsVC.h"
#import "CRPrivacySecurityVC.h"
#import "CRAboutUsVC.h"
#import "CRMeHeaderView.h"
#import "CRMeFuncView.h"
#import "CRMeItemsView.h"
#import "CRUserApiManager.h"
#import "CRUserInfoModel.h"
@interface CRMeVC ()<CRMeHeaderViewDelegate,CRMeFuncViewDelegate, CRMeItemsViewDelegate, CRSettingsVCDelegate>
@property(nonatomic, strong)CRMeHeaderView *headerView;
@property(nonatomic, strong)CRMeFuncView *funcView;
@property(nonatomic, strong)CRMeItemsView *itemsView;
@property(nonatomic, strong)CRUserInfoModel *userInfoModel;
@end

@implementation CRMeVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.isNavBarHidden = YES;
    [self setSubView];
  
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    [self getData];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    [self.view addSubview:self.headerView];
    [self.headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.left.right.equalTo(self.view);
    }];
    
    [self setFunAndItemView];
}

///重新设置view
- (void)setFunAndItemView
{
    if (self.funcView) {
        [self.funcView removeFromSuperview];
        self.funcView = nil;
    }
    
    if (self.itemsView) {
        [self.itemsView removeFromSuperview];
        self.itemsView = nil;
    }
    
    self.funcView = [[CRMeFuncView alloc] initWithFrame:CGRectZero];
    self.funcView.delegate = self;
    [self.view addSubview:self.funcView];
    CGFloat h = ((Screen_W - 56)/3)*95/106;
    [self.funcView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerView.mas_bottom).offset(24);
        make.left.right.equalTo(self.view).inset(20);
        make.height.offset(h);
    }];
    
    self.itemsView = [[CRMeItemsView alloc] initWithFrame:CGRectZero];
    self.itemsView.delegate = self;
    [self.view addSubview:self.itemsView];
    [self.itemsView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.funcView.mas_bottom).offset(12);
        make.left.right.equalTo(self.view).inset(20);
        make.height.offset(204);
    }];
    
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate
#pragma CRMeHeaderViewDelegate
- (void)crMeHeaderViewDelegateWithEditClick
{
    CRUserInfoVC *vc = [CRUserInfoVC new];
    vc.model = self.userInfoModel;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma CRMeFuncViewDelegate
- (void)crMeFuncViewDelegateClick:(NSInteger)type
{
    if (type == 0) {
        CRMessageCenterVC *vc = [CRMessageCenterVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }else if(type == 1){
        CRSupportVC *vc = [CRSupportVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }else{
        CRAccountManagementVC *vc = [CRAccountManagementVC new];
        vc.model = self.userInfoModel;
        [self.navigationController pushViewController:vc animated:YES];
    }
}

#pragma CRMeItemsViewDelegate
- (void)crMeItemsViewDelegateClick:(NSInteger)tag
{
    if (tag == 1000) {
        CRSettingsVC *vc = [CRSettingsVC new];
        vc.delegate = self;
        [self.navigationController pushViewController:vc animated:YES];
    }else if (tag == 1001){
        [self.navigationController pushViewController:[CRPrivacySecurityVC new] animated:YES];
    }else{
        [self.navigationController pushViewController:[CRAboutUsVC new] animated:YES];
    }
}

#pragma CRSettingsVCDelegate
- (void)crSettingsVCDelegateWithChangeLanguage
{
    [self setFunAndItemView];
}

#pragma mark - Event Response


#pragma mark - Network Requests
- (void)getData
{
    [CRUserApiManager doGetMartUserInfoWithResult:^(NSDictionary * _Nonnull data, NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            self.userInfoModel = [CRUserInfoModel mj_objectWithKeyValues:data];
            WPSetUserDefaults(self.userInfoModel.UserCode, WP_UserCode);
            [self.headerView configViewWithModel:self.userInfoModel];
        }
    }];
}

#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (CRMeHeaderView*)headerView
{
    if (!_headerView) {
        _headerView = [[CRMeHeaderView alloc] initWithFrame:CGRectZero];
        _headerView.delegate = self;
    }
    return _headerView;
}

//- (CRMeFuncView*)funcView
//{
//    if (!_funcView) {
//        _funcView = [[CRMeFuncView alloc] initWithFrame:CGRectZero];
//        _funcView.delegate = self;
//    }
//    return _funcView;
//}
//
//- (CRMeItemsView*)itemsView
//{
//    if (!_itemsView) {
//        _itemsView = [[CRMeItemsView alloc] initWithFrame:CGRectZero];
//        _itemsView.delegate = self;
//    }
//    return _itemsView;
//}

@end
