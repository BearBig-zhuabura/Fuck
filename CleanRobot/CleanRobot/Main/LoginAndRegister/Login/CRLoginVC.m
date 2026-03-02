//
//  CRLoginVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#import "CRLoginVC.h"
#import "CRVerificationCodeVC.h"
#import "CRForgetPwdVC.h"
#import "CRRegisterVC.h"
#import "CRPrivacySecurityDetailVC.h"
#import "CREmailView.h"
#import "CRPasswordView.h"
#import "CRAgreementView.h"
#import "CRCommonViews.h"
#import "WPKeyWindowManager.h"
#import "CRLoginAndRegisterApiManager.h"
@interface CRLoginVC ()<CREmailViewDelegate, CRPasswordViewDelegate, CRAgreementViewDelegate>
{
    BOOL _isChange; //切换登录方式 默认邮箱密码
    BOOL _isCheck; //勾选协议
    BOOL _isEmailVaild;
    BOOL _isPwdVaild;
    NSString *_emails;
    NSString *_pwd;
}
@property (nonatomic, strong)UIView *contentView;
@property (nonatomic, strong)UIButton *navRBtn;
@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UILabel *descLabel;
@property (nonatomic, strong)CREmailView *emailView;
@property (nonatomic, strong)CRPasswordView *pwdView;
@property (nonatomic, strong)CRAgreementView *agreementView;
@property (nonatomic, strong)UIButton *opBtn;
@property (nonatomic, strong)UIButton *forgetPwdBtn;
@end

@implementation CRLoginVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    _isChange = NO;
    _isCheck = NO;
    [self setNav];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setNav
{
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    [button setTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"emailOTPLogin"] forState:UIControlStateNormal];
    [button setTitleColor:Color_Theme_131F27 forState:UIControlStateNormal];
    button.titleLabel.font = PoppinsFontRegular(FontSize14);
    self.navRBtn = button;
    [button addTarget:self action:@selector(changeLoginMethod) forControlEvents:UIControlEventTouchUpInside];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:button];
}


- (void)setSubView
{
    UIScrollView *scrollView = [[UIScrollView alloc] init];
    scrollView.showsVerticalScrollIndicator = NO;
    [self.view addSubview:scrollView];
    
    [scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    UIView *contentView = [[UIView alloc] init];
    self.contentView = contentView;
    [scrollView addSubview:contentView];
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(scrollView);
        make.width.equalTo(scrollView);
    }];
    
    // 标题
    self.titleLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"login"] textColor:Color_Theme_131F27 textFont:PoppinsFontLight(FontSize40)];
    [contentView addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    self.descLabel = [CRCommonViews createDescLabelWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"sendVerificationCodeToEmain"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize16)];
    [contentView addSubview:self.descLabel];
    self.descLabel.hidden = YES;
    [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(8);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(48);
    }];
    
    //邮箱输入框
    [contentView addSubview:self.emailView];
    [self.emailView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    //密码输入框
    [contentView addSubview:self.pwdView];
    [self.pwdView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.emailView.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    // 协议勾选区域
    [contentView addSubview:self.agreementView];
    [self.agreementView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.pwdView.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(44);
    }];
    
    //操作按钮
    self.opBtn = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"login"] titleColor:Color_Theme_131F27_40 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27_10 radius:34.f borderWidth:0 borderColor:Color_Theme_131F27_10];
    [self.opBtn addTarget:self action:@selector(opBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    self.opBtn.userInteractionEnabled = NO;
    [contentView addSubview:self.opBtn];
    [self.opBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.agreementView.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(68);
    }];
    
    //忘记密码
    self.forgetPwdBtn = [CRCommonViews createForgetPwdBtn];
    [self.forgetPwdBtn addTarget:self action:@selector(forgetPwdClick) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:self.forgetPwdBtn];
    [self.forgetPwdBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.opBtn.mas_bottom).offset(20);
        make.bottom.equalTo(contentView.mas_bottom).offset(-20);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(32);
    }];
    
    //建一个新账户
    UILabel *createLabel = [CRCommonViews createCanTapLabelWithText:[NSString stringWithFormat:@"%@%@",[[WPLanguageUtil sharedManager] localizedStringForKey:@"noAccount"],[[WPLanguageUtil sharedManager] localizedStringForKey:@"createOne"]] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    [createLabel wp_setClickableTextStyleWithColor:Color_Theme_131F27
                                                 font:PoppinsFontSemiBold(FontSize12)
                                           isUnderline:YES];
    [createLabel wp_addClickableTexts:@[[[WPLanguageUtil sharedManager] localizedStringForKey:@"createOne"]] clickBlock:^(UILabel *label, NSString *tapText, NSRange range) {
        if ([tapText isEqualToString:[[WPLanguageUtil sharedManager] localizedStringForKey:@"createOne"]]) {
            CRRegisterVC *vc = [CRRegisterVC new];
            vc.sourcePage = @"login";
            vc.email = self->_emails;
            [self.navigationController pushViewController:vc animated:YES];
        }
    }];
    [self.view addSubview:createLabel];
    [createLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view).offset(-36);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(32);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate
#pragma CREmailViewDelegate
- (void)crEmailViewDelegateWithText:(NSString *)text isValid:(BOOL)isValid
{
    _emails = text;
    _isEmailVaild = isValid;
    [self updateBtnStates];
}

#pragma CRPasswordViewDelegate
- (void)crPasswordViewDelegateWithPwd:(NSString *)pwd isValid:(BOOL)isValid type:(NSInteger)type
{
    _pwd = pwd;
    _isPwdVaild = isValid;
    [self updateBtnStates];
}

#pragma CRAgreementViewDelegate
- (void)crAgreementViewDelegateWithIsCheck:(BOOL)isCheck
{
    _isCheck = isCheck;
    [self updateBtnStates];
}

- (void)crAgreementViewDelegateWithClick:(NSInteger)tag
{
    CRPrivacySecurityDetailVC *vc = [CRPrivacySecurityDetailVC new];
    vc.tag = tag;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - Event Response
//切换登录方式
- (void)changeLoginMethod
{
    _isChange = !_isChange;
    if (_isChange) {
        [self.navRBtn setTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"passwordLogin"] forState:UIControlStateNormal];
        self.titleLabel.text = [[WPLanguageUtil sharedManager] localizedStringForKey:@"emailin"];
        
        self.descLabel.hidden = NO;
        self.pwdView.hidden = YES;
        self.agreementView.hidden = YES;
        self.forgetPwdBtn.hidden = YES;
        
        [self.opBtn setTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"next"] forState:UIControlStateNormal];
        
        [self.emailView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.descLabel.mas_bottom).offset(20);
            make.left.right.equalTo(self.contentView).inset(20);
        }];
        
        [self.opBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.emailView.mas_bottom).offset(20);
            make.left.right.equalTo(self.contentView).inset(20);
            make.bottom.equalTo(self.contentView.mas_bottom).offset(-20);
            make.height.offset(68);
        }];
        
    }else{
        [self.navRBtn setTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"emailOTPLogin"] forState:UIControlStateNormal];
        self.titleLabel.text = [[WPLanguageUtil sharedManager] localizedStringForKey:@"login"];
        
        self.descLabel.hidden = YES;
        self.pwdView.hidden = NO;
        self.agreementView.hidden = NO;
        self.forgetPwdBtn.hidden = NO;
        
        [self.opBtn setTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"login"] forState:UIControlStateNormal];
        
        [self.emailView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.titleLabel.mas_bottom).offset(20);
            make.left.right.equalTo(self.contentView).inset(20);
        }];
        
        [self.opBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.agreementView.mas_bottom).offset(20);
            make.left.right.equalTo(self.contentView).inset(20);
            make.height.offset(68);
        }];
    }
    
    [self updateBtnStates];
    
}

- (void)opBtnClicked
{
    if (_isChange) {
        CRVerificationCodeVC *vc = [CRVerificationCodeVC new];
        vc.sourcePage = @"login";
        vc.emails = _emails;
        [self.navigationController pushViewController:vc animated:YES];
    }else{
        [self pwdLogin];
    }
}

- (void)forgetPwdClick
{
    CRForgetPwdVC *vc = [CRForgetPwdVC new];
    vc.email = _emails;
    [self.navigationController pushViewController:vc animated:YES];
}
#pragma mark - Network Requests
- (void)pwdLogin
{
    NSDictionary *params = @{
        @"Email": _emails,
        @"Password": _pwd
    };
    
    [CRLoginAndRegisterApiManager doLoginBySMSEmailPasswordWithParameters:params result:^(NSDictionary * _Nonnull data, NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            [MBProgressHUD showTips:[[WPLanguageUtil sharedManager] localizedStringForKey:@"loginSuccess"]];
            WPSetUserDefaults(self->_emails, WP_Account);
            WPSetUserDefaults(data[@"access_token"]?:@"", WP_Token);
            WPSetUserDefaults(data[@"token_type"]?:@"", WP_Token_Type);
            WPSetUserDefaults(data[@"expires_in"], WP_Expires);
            [[WPKeyWindowManager sharedWindow] showTabBarView];
        }
    }];
}


#pragma mark - Public Methods


#pragma mark - Private Methods
// 更新按钮enabled
- (void)updateBtnStates
{
    if (_isEmailVaild && _isChange) {
        [self setOpBtnEnabled:YES];
    }else{
        if (_isEmailVaild && _isPwdVaild && _isCheck) {
            [self setOpBtnEnabled:YES];
        }else{
            [self setOpBtnEnabled:NO];
        }
    }
}

- (void)setOpBtnEnabled:(BOOL)isEnabled
{
    if (isEnabled) {
        self.opBtn.backgroundColor = Color_Theme_131F27;
        [self.opBtn setTitleColor:Color_White forState:UIControlStateNormal];
        self.opBtn.userInteractionEnabled = YES;
    }else{
        self.opBtn.backgroundColor = Color_Theme_131F27_10;
        [self.opBtn setTitleColor:Color_Theme_131F27_40 forState:UIControlStateNormal];
        self.opBtn.userInteractionEnabled = NO;
    }
}

#pragma mark - Setters


#pragma mark - Getters
- (CREmailView*)emailView
{
    if (!_emailView) {
        _emailView = [[CREmailView alloc] initWithFrame:CGRectZero];
        _emailView.delegate = self;
        NSString *account = WPGetUserDefaults(WP_Account);
        if (WPStrIsNotEmpty(self.email) || WPStrIsNotEmpty(account)) {
            _emails = self.email?:account;
            _isEmailVaild = YES;
            [_emailView configViewWithText:self.email?:account];
        }
    }
    return _emailView;
}

- (CRPasswordView*)pwdView
{
    if (!_pwdView) {
        _pwdView = [[CRPasswordView alloc] initWithFrame:CGRectZero isShowLeftIcon:YES type:0];
        _pwdView.delegate = self;
    }
    return _pwdView;
}

- (CRAgreementView*)agreementView
{
    if (!_agreementView) {
        _agreementView = [[CRAgreementView alloc] initWithFrame:CGRectZero];
        _agreementView.delegate = self;
    }
    return _agreementView;
}

@end
