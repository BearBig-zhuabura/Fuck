//
//  CRNetworkConfigurationVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/26.
//

#import "CRNetworkConfigurationVC.h"
#import "CRCommonViews.h"
#import "CRTextFiledView.h"
#import "CRPasswordView.h"
#import "WPWifiUtil.h"
@interface CRNetworkConfigurationVC ()<CRTextFiledViewDelegate, CRPasswordViewDelegate>
{
    BOOL _wifiNameIsVaild;
    BOOL _wifiPwdIsVaild;
    NSString *_wifiName;
    NSString *_wifiPwd;
    NSString *_wifiMac;
}
@property(nonatomic, strong)UILabel *wifiNameLabel;
@property(nonatomic, strong)CRTextFiledView *wifiNameView;
@property(nonatomic, strong)CRPasswordView *wifiPwdView;
@property(nonatomic, strong)UIButton *continueBtn;

@end

@implementation CRNetworkConfigurationVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"networkConfiguration"];
    _wifiNameIsVaild = NO;
    _wifiPwdIsVaild = NO;
    _wifiName = @"";
    _wifiPwd = @"";
    _wifiMac = @"";
    [self setSubView];
    [self getWiFiName];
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
    UILabel *descLabel0 = [CRCommonViews createDescLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"currentWiFi"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize14)];
    [contentView addSubview:descLabel0];
    
    [descLabel0 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(contentView).offset(12);
    }];
    
    [contentView addSubview:self.wifiNameLabel];
    [self.wifiNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(descLabel0.mas_bottom).offset(12);
    }];
    
    UILabel *descLabel1 = [CRCommonViews createDescLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"enterTheNewHomeWi-FiInformation"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize14)];
    [contentView addSubview:descLabel1];
    
    [descLabel1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(self.wifiNameLabel.mas_bottom).offset(12);
    }];
    
    UILabel *descLabel2 = [CRCommonViews createDescLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"supportsOnly2.4"] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize14)];
    [contentView addSubview:descLabel2];
    [descLabel2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(descLabel1.mas_bottom).offset(8);
    }];
    
    [self.view addSubview:self.wifiNameView];
    [self.wifiNameView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(descLabel2.mas_bottom).offset(20);
        make.height.offset(64);
    }];
    
    [self.view addSubview:self.wifiPwdView];
    [self.wifiPwdView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.wifiNameView.mas_bottom).offset(12);
        make.height.offset(64);
    }];
    
    self.continueBtn = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"continue.4"] titleColor:Color_Theme_131F27_40 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27_10 radius:34.f borderWidth:0 borderColor:Color_Theme_131F27_10];
    [self.continueBtn addTarget:self action:@selector(continueClick) forControlEvents:UIControlEventTouchUpInside];
    self.continueBtn.userInteractionEnabled = NO;
    [contentView addSubview:self.continueBtn];
    [self.continueBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.wifiPwdView.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(68);
        make.bottom.equalTo(contentView.mas_bottom).offset(-20);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate
#pragma CRTextFiledViewDelegate
-(void)crTextFiledViewDelegateWithText:(NSString *)text isValid:(BOOL)isValid
{
    _wifiName = text;
    _wifiNameIsVaild = isValid;
    [self updateBtnStates];
}

#pragma CRPasswordViewDelegate
- (void)crPasswordViewDelegateWithPwd:(NSString *)pwd isValid:(BOOL)isValid type:(NSInteger)type
{
    _wifiPwd = pwd;
    _wifiPwdIsVaild = isValid;
    [self updateBtnStates];
}

#pragma mark - Event Response
- (void)continueClick
{

}

#pragma mark - Network Requests

- (void)getWiFiName
{
    [[WPWifiUtil sharedUtil] getCurrentWiFiInfoWithCompletion:^(NSString * _Nullable ssid, NSString * _Nullable bssid, NSError * _Nullable error) {
        self->_wifiName = ssid;
        self->_wifiNameIsVaild = YES;
        self->_wifiMac = bssid;
        self.wifiNameLabel.text = ssid;
        [self.wifiNameView configViewWithText:ssid];
    }];
}

#pragma mark - Public Methods


#pragma mark - Private Methods
- (void)updateBtnStates
{
    if (_wifiNameIsVaild && _wifiPwdIsVaild) {
        self.continueBtn.backgroundColor = Color_Theme_131F27;
        [self.continueBtn setTitleColor:Color_White forState:UIControlStateNormal];
        self.continueBtn.userInteractionEnabled = YES;
        
    }else{
        self.continueBtn.backgroundColor = Color_Theme_131F27_10;
        [self.continueBtn setTitleColor:Color_Theme_131F27_40 forState:UIControlStateNormal];
        self.continueBtn.userInteractionEnabled = NO;
    }
}

#pragma mark - Setters


#pragma mark - Getters

- (UILabel*)wifiNameLabel
{
    if (!_wifiNameLabel) {
        _wifiNameLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _wifiNameLabel.textColor = Color_Theme_131F27;
        _wifiNameLabel.font = PoppinsFontRegular(FontSize14);
    }
    return _wifiNameLabel;
}

- (CRTextFiledView*)wifiNameView
{
    if (!_wifiNameView) {
        _wifiNameView = [[CRTextFiledView alloc] initWithFrame:CGRectZero];
        _wifiNameView.delegate = self;
    }
    return _wifiNameView;
}

- (CRPasswordView*)wifiPwdView
{
    if (!_wifiPwdView) {
        _wifiPwdView = [[CRPasswordView alloc] initWithFrame:CGRectZero isShowLeftIcon:YES type:2];
        _wifiPwdView.delegate = self;
    }
    return _wifiPwdView;
}

@end
