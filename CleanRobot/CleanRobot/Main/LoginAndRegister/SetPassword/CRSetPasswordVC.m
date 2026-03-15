//
//  CRSetPasswordVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/14.
//

#import "CRSetPasswordVC.h"
#import "CRLoginVC.h"
#import "CRCommonViews.h"
#import "CRPasswordView.h"
#import "CRLoginAndRegisterApiManager.h"
#import "CRUserApiManager.h"
#import "WPKeyWindowManager.h"
@interface CRSetPasswordVC ()<CRPasswordViewDelegate>
{
    BOOL _isPwdVaild;
    BOOL _isSurePwdVaild;
    NSString *_pwd;
    NSString *_surePwd;
}
@property (nonatomic, strong)CRPasswordView *pwdView;
@property (nonatomic, strong)CRPasswordView *surePwdView;
@property (nonatomic, strong)UIButton *confirmBtn;
@end

@implementation CRSetPasswordVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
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
    
    //标题
    NSString *title = @"";
    if ([self.sourcePage isEqualToString:@"register"]) {
        title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"setPassword"];
    }else{
        title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"setNewPassword"];
    }
    UILabel *titleLabel = [CRCommonViews createTitleLabelWithText:title textColor:Color_Theme_131F27 textFont:PoppinsFontLight(FontSize40)];
    [contentView addSubview:titleLabel];
    
    //描述
    UILabel *descLabel = [CRCommonViews createDescLabelWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"setYourPasswordConfirm"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize16)];
    [contentView addSubview:descLabel];
    
    // 新密码
    [contentView addSubview:self.pwdView];
    
    //确认新密码
    [contentView addSubview:self.surePwdView];
    
    //确认按钮
    NSString *btnTitle = [[WPLanguageUtil sharedManager] localizedStringForKey:@"confirm"];
    if ([self.sourcePage isEqualToString:@"changePassword"]) {
        btnTitle = [[WPLanguageUtil sharedManager] localizedStringForKey:@"continue"];
    }
    self.confirmBtn = [CRCommonViews createOpButtonWithTitle:btnTitle titleColor:Color_Theme_131F27_40 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27_10 radius:34.f borderWidth:0 borderColor:Color_Theme_131F27_10];
    [self.confirmBtn addTarget:self action:@selector(confirmClick) forControlEvents:UIControlEventTouchUpInside];
    self.confirmBtn.userInteractionEnabled = NO;
    [contentView addSubview:self.confirmBtn];
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLabel.mas_bottom).offset(8);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [self.pwdView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(descLabel.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [self.surePwdView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.pwdView.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [self.confirmBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.surePwdView.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(68);
        make.bottom.equalTo(contentView.mas_bottom).offset(-20);
    }];
}



#pragma mark - System Delegate


#pragma mark - Custom Delegate
#pragma CRPasswordViewDelegate
- (void)crPasswordViewDelegateWithPwd:(NSString *)pwd isValid:(BOOL)isValid type:(NSInteger)type
{
    if (type == 1) {
        _surePwd = pwd;
        _isSurePwdVaild = isValid;
        [self.surePwdView configViewWithPwd:_pwd];
    }else{
        _pwd = pwd;
        _isPwdVaild = isValid;
    }
    [self updateBtnStates];
}

#pragma mark - Event Response
- (void)confirmClick
{
    if ([self.sourcePage isEqualToString:@"register"]) {
        [self registerAccount];
    }else{
        [self updatePassword];
    }
}

#pragma mark - Network Requests

- (void)registerAccount
{
    NSDictionary *params = @{
      @"Email": self.email,
      @"Password": _pwd,
      @"Code": self.code,
      @"CountryID": @(self.regionId)
    };
    [CRLoginAndRegisterApiManager doRegisterBySMSEmailCodeWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            [self gotoLoginPage];
        }
    }];
}

- (void)updatePassword
{
    NSDictionary *params = @{
      @"Email": self.email,
      @"Password": _pwd,
      @"Code": self.code
    };
    [CRUserApiManager doResetPasswordWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            if ([self.sourcePage isEqualToString:@"changePassword"]) {
                [self showAlert];
            }else{
                [MBProgressHUD showTips: [[WPLanguageUtil sharedManager] localizedStringForKey:@"updatePwdSuccess"]];
                [self gotoLoginPage];
            }
        }
    }];
}


#pragma mark - Public Methods


#pragma mark - Private Methods

- (void)showAlert
{
    [WPAlertView alertWithTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"reminder"] message: [[WPLanguageUtil sharedManager] localizedStringForKey:@"passwordChangedSuccess"] singleButtonTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"loginAgain"] singleAction:^{
        [self gotoLoginPage];
    }];
}

- (void)gotoLoginPage
{
    WPSetUserDefaults(self.email, WP_Account);
    [MBProgressHUD showTips: [[WPLanguageUtil sharedManager] localizedStringForKey:@"registerSuccess"]];
    [[WPKeyWindowManager sharedWindow] showLoginView:self];
}


- (void)updateBtnStates
{
    if (_isPwdVaild && _isSurePwdVaild && [_pwd isEqualToString:_surePwd]) {
        self.confirmBtn.backgroundColor = Color_Theme_131F27;
        [self.confirmBtn setTitleColor:Color_White forState:UIControlStateNormal];
        self.confirmBtn.userInteractionEnabled = YES;
        
    }else{
        self.confirmBtn.backgroundColor = Color_Theme_131F27_10;
        [self.confirmBtn setTitleColor:Color_Theme_131F27_40 forState:UIControlStateNormal];
        self.confirmBtn.userInteractionEnabled = NO;
    }
}

#pragma mark - Setters


#pragma mark - Getters
- (CRPasswordView*)pwdView
{
    if (!_pwdView) {
        _pwdView = [[CRPasswordView alloc] initWithFrame:CGRectZero isShowLeftIcon:NO type:0];
        _pwdView.delegate = self;
    }
    return _pwdView;
}

- (CRPasswordView*)surePwdView
{
    if (!_surePwdView) {
        _surePwdView = [[CRPasswordView alloc] initWithFrame:CGRectZero isShowLeftIcon:NO type:1];
        _surePwdView.delegate = self;
    }
    return _surePwdView;
}

@end
