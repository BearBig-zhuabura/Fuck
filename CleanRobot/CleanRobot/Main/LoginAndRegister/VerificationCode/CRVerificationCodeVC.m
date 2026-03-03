//
//  CRVerificationCodeVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/14.
//

#import "CRVerificationCodeVC.h"
#import "CRSetPasswordVC.h"
#import "CRCommonViews.h"
#import "CRCommonApiManager.h"
#import "CRLoginAndRegisterApiManager.h"
#import "CRUserApiManager.h"
#import "WPKeyWindowManager.h"
// 状态
typedef NS_ENUM(NSInteger, VerificationState) {
    VerificationState_Initial,    // 初始状态（未输入）
    VerificationState_Inputting,  // 输入中状态
    VerificationState_Completed   // 输入完成状态
};

@interface CRVerificationCodeVC ()
{
    NSTimer *_countdownTimer;
    NSInteger _countdownSeconds;
}

@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UIButton *resendBtn;
@property (nonatomic, strong) UIView *codeContainerView; // 验证码输入框容器
@property (nonatomic, strong) NSMutableArray <UILabel *> *codeLabels; // 6个验证码显示框
@property (nonatomic, strong) UITextField *codeTextField; // 系统数字键盘输入框（隐藏）
@property (nonatomic, strong) UIButton *confirmBtn;

@property (nonatomic, assign) VerificationState currentState;
@end

@implementation CRVerificationCodeVC

#pragma mark - Life Cycle
- (void)viewDidLoad
{
    [super viewDidLoad];
    
    if ([self.sourcePage isEqualToString:@"changeEmail"]) {
        self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"changeEmail"];
    }else if ([self.sourcePage isEqualToString:@"changePassword"]){
        self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"changePassword"];
    }
    
    _countdownSeconds = 120;
    [self setSubView];
    [self updateState:VerificationState_Initial];
    
    //文本变化通知
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(textFieldTextDidChange:)
                                                 name:UITextFieldTextDidChangeNotification
                                               object:self.codeTextField];
    
    [self getCodeData];
}

- (void)dealloc
{
    [_countdownTimer invalidate];
    _countdownTimer = nil;
    // 移除通知
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UITextFieldTextDidChangeNotification object:self.codeTextField];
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
    NSString *titleLabelText = [[WPLanguageUtil sharedManager]localizedStringForKey:@"emailVerification"];
    if ([self.sourcePage isEqualToString:@"changeEmail"] || [self.sourcePage isEqualToString:@"changePassword"]) {
        titleLabelText = [[WPLanguageUtil sharedManager]localizedStringForKey:@"accountVerification"];
    }
    self.titleLabel = [CRCommonViews createTitleLabelWithText:titleLabelText textColor:Color_Theme_131F27 textFont:PoppinsFontLight(40)];
    [contentView addSubview:self.titleLabel];
    
    //描述文本
    if ([self.sourcePage isEqualToString:@"changeEmail"]) {
        self.descLabel = [CRCommonViews createDescLabelWithText:[NSString stringWithFormat:@"%@\n%@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"tapSentCodeToEmail"],self.emails] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize16) specialText:self.emails specialTextColor:Color_Theme_131F27 specialTextFont:PoppinsFontRegular(FontSize16)];
        [self.descLabel wp_addClickableTexts:@[self.emails] clickBlock:^(UILabel *label, NSString *tapText, NSRange range) {
            if ([tapText isEqualToString:self.emails]) {
                if (self->_countdownSeconds >0 && self->_countdownSeconds < 120) {
                    [MBProgressHUD showTips:[[WPLanguageUtil sharedManager]localizedStringForKey:@"codeSent"]];
                }else{
                    [self reGetCode];
                }
            }
        }];
    }else{
        self.descLabel = [CRCommonViews createDescLabelWithText:[NSString stringWithFormat:@"%@\n%@\n%@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"codeWillBeSentTo"],self.emails,[[WPLanguageUtil sharedManager]localizedStringForKey:@"codeExpires"]] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize16)];
    }
    
    [contentView addSubview:self.descLabel];
    
    //重新发送按钮
    self.resendBtn = [[UIButton alloc] init];
    [self.resendBtn setBackgroundColor: Color_Theme_131F27_4];
    [self.resendBtn setTitle:[NSString stringWithFormat:@"%@ %lds", [[WPLanguageUtil sharedManager]localizedStringForKey:@"resend"],self->_countdownSeconds] forState:UIControlStateNormal];
    [self.resendBtn setTitleColor:Color_Theme_131F27_40 forState:UIControlStateNormal];
    self.resendBtn.titleLabel.font = PoppinsFontMedium(FontSize12);
    [self.resendBtn addTarget:self action:@selector(resendBtnClicked:) forControlEvents:UIControlEventTouchUpInside];
    self.resendBtn.layer.cornerRadius = 8.f;
    self.resendBtn.layer.masksToBounds = YES;
    [contentView addSubview:self.resendBtn];
    
    //隐藏的输入框（用于唤起系统数字键盘）
    self.codeTextField = [[UITextField alloc] init];
    self.codeTextField.keyboardType = UIKeyboardTypeNumberPad; // 系统数字键盘
    self.codeTextField.alpha = 0;
    self.codeTextField.userInteractionEnabled = YES;
    self.codeTextField.textContentType = UITextContentTypeOneTimeCode;
    [contentView addSubview:self.codeTextField];
    
    //验证码输入容器
    self.codeContainerView = [[UIView alloc] init];
    self.codeContainerView.userInteractionEnabled = YES;
    [self.codeContainerView addGestureRecognizer:[[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(inputClick)]];
    [contentView addSubview:self.codeContainerView];
    
    // 初始化6个验证码显示框
    self.codeLabels = [NSMutableArray arrayWithCapacity:6];
    for (int i = 0; i < 6; i++) {
        UILabel *label = [[UILabel alloc] init];
        label.textAlignment = NSTextAlignmentCenter;
        label.font = PoppinsFontBold(FontSize24);
        label.layer.cornerRadius = 16.f;
        label.layer.masksToBounds = YES;
        label.backgroundColor = Color_White;
        [self.codeContainerView addSubview:label];
        [self.codeLabels addObject:label];
    }
    
    //确认按钮
    self.confirmBtn = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"confirm"] titleColor:Color_Theme_131F27_40 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27_10 radius:34.f borderWidth:0 borderColor:Color_Theme_131F27_10];
    [self.confirmBtn addTarget:self action:@selector(confirmBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:self.confirmBtn];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(8);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [self.resendBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.descLabel.mas_bottom).offset(8);
        make.left.equalTo(contentView).offset(20);
        make.width.offset(100);
        make.height.offset(30);
    }];
    
    [self.codeContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.resendBtn.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(80);
    }];
    
    CGFloat itemWidth = ([UIScreen mainScreen].bounds.size.width - 40 - 15) / 6;
    for (int i = 0; i < self.codeLabels.count; i++) {
        UILabel *label = self.codeLabels[i];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.equalTo(self.codeContainerView);
            make.width.offset(itemWidth);
            if (i == 0) {
                make.left.equalTo(self.codeContainerView);
            } else {
                make.left.equalTo(self.codeLabels[i-1].mas_right).offset(3);
            }
        }];
    }
    
    [self.codeTextField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.left.right.equalTo(self.codeContainerView);
    }];
    
    [self.confirmBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.codeContainerView.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(68);
        make.bottom.equalTo(contentView.mas_bottom).offset(-20);
    }];
}

// 文本变化监听
- (void)textFieldTextDidChange:(NSNotification *)notification
{
    UITextField *textField = notification.object;
    NSString *text = textField.text;
    
    //过滤非数字字符
    NSString *numberText = [[text componentsSeparatedByCharactersInSet:[[NSCharacterSet decimalDigitCharacterSet] invertedSet]] componentsJoinedByString:@""];
    //限制最多6位
    if (numberText.length > 6) {
        numberText = [numberText substringToIndex:6];
        textField.text = numberText;
    }
    
    //更新验证码显示
    [self updateCodeDisplay:numberText];
    
    //更新状态
    if (numberText.length == 0) {
        [self updateState:VerificationState_Initial];
    } else if (numberText.length < 6) {
        [self updateState:VerificationState_Inputting];
        //确保键盘始终激活
        if (![textField isFirstResponder]) {
            [textField becomeFirstResponder];
        }
    } else {
        [self updateState:VerificationState_Completed];
    }
}

#pragma mark - 验证码显示更新
- (void)updateCodeDisplay:(NSString *)code
{
    for (int i = 0; i < self.codeLabels.count; i++) {
        UILabel *label = self.codeLabels[i];
        if (i < code.length) {
            label.text = [code substringWithRange:NSMakeRange(i, 1)];
        } else {
            label.text = @"";
        }
    }
}

#pragma mark - Event Response
// 重新发送验证码逻辑
- (void)resendBtnClicked:(UIButton *)btn
{
    [self reGetCode];
}

//点击验证码区域 唤起键盘
- (void)inputClick
{
    [self.codeTextField becomeFirstResponder];
}

//确认
- (void)confirmBtnClicked
{
    [self.codeTextField resignFirstResponder];
    if ([self.sourcePage isEqualToString:@"login"]) {
        [self codeLogin];
    }else{
        [self checkCode];
    }
    
}

// 点击空白处收起键盘
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event
{
    [self.codeTextField resignFirstResponder];
}

#pragma mark - Network Requests

///获取验证码
- (void)getCodeData
{
    NSDictionary *params = @{
        @"toEmail": self.emails,
        @"type": [self.sourcePage isEqualToString:@"forgetPwd"]? @2: @1
    };
    [CRCommonApiManager doGetSendEmailCodeWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            [MBProgressHUD showTips: [[WPLanguageUtil sharedManager]localizedStringForKey:@"codeSendSuccess"]];
            [self startCountdown];
            // 延迟唤起键盘
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self.codeTextField becomeFirstResponder];
            });
        }
    }];
}

///验证码验证
- (void)checkCode
{
    NSDictionary *params = @{
        @"email": self.emails,
        @"inputCode": self.codeTextField.text
    };
    [CRCommonApiManager doGetValidateEmailVerificationCodeWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            if ([self.sourcePage isEqualToString:@"changeEmail"]) {
                [self updateUserInfo];
            }else{
                [self gotoSetPassword];
            }
        }
    }];
}

- (void)codeLogin
{
    NSDictionary *params = @{
        @"Email": self.emails,
        @"Code": self.codeTextField.text
    };
    [CRLoginAndRegisterApiManager doLoginBySMSEmailCodeWithParameters:params result:^(NSDictionary * _Nonnull data, NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            [MBProgressHUD showTips: [[WPLanguageUtil sharedManager]localizedStringForKey:@"loginSuccess"]];
            WPSetUserDefaults(self.emails, WP_Account);
            WPSetUserDefaults(data[@"access_token"]?:@"", WP_Token);
            WPSetUserDefaults(data[@"token_type"]?:@"", WP_Token_Type);
            WPSetUserDefaults(data[@"expires_in"], WP_Expires);
            [[WPKeyWindowManager sharedWindow] showTabBarView];
        }
    }];
}

- (void)updateUserInfo
{
    NSDictionary *params = @{
        @"Email": self.emails,
        @"Name": self.nickName,
        @"CountryID": @(self.regionId),
        @"HeadImage": self.avatar
      };
    
    [CRUserApiManager doUpdateUserInfoWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            WPSetUserDefaults(self.emails, WP_Account);
            [MBProgressHUD showTips: [[WPLanguageUtil sharedManager]localizedStringForKey:@"updatedEmailSuccess"]];
            [[WPKeyWindowManager sharedWindow] showLoginView:self];
        }
    }];
}

#pragma mark - Public Methods


#pragma mark - Private Methods
- (void)reGetCode
{
    _countdownSeconds = 120;
    [self startCountdown];
    [self.resendBtn setTitle:[NSString stringWithFormat:@"%@ %lds", [[WPLanguageUtil sharedManager]localizedStringForKey:@"resend"],_countdownSeconds] forState:UIControlStateNormal];
    [self.resendBtn setTitleColor:Color_Theme_131F27_40 forState:UIControlStateNormal];
    self.resendBtn.userInteractionEnabled = NO;
    
    // 清空原有输入
    self.codeTextField.text = @"";
    [self updateCodeDisplay:@""];
    [self updateState:VerificationState_Initial];
    [self.codeTextField becomeFirstResponder];
    
    [self getCodeData];
}


- (void)gotoSetPassword
{
    CRSetPasswordVC *setPwdVC = [CRSetPasswordVC new];
    setPwdVC.sourcePage = self.sourcePage;
    setPwdVC.email = self.emails;
    setPwdVC.code = self.codeTextField.text;
    setPwdVC.regionId = self.regionId;
    [self.navigationController pushViewController:setPwdVC animated:YES];
}


//倒计时逻辑
- (void)startCountdown
{
    // 先销毁旧定时器
    if (_countdownTimer != nil) {
        [_countdownTimer invalidate];
    }
    _countdownTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateCountdown) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:_countdownTimer forMode:NSRunLoopCommonModes];
}

- (void)updateCountdown
{
    _countdownSeconds--;
    if (_countdownSeconds <= 0) {
        [_countdownTimer invalidate];
        _countdownTimer = nil;
        [self.resendBtn setTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"resend"] forState:UIControlStateNormal];
        [self.resendBtn setTitleColor:Color_Theme_EB813B forState:UIControlStateNormal];
        self.resendBtn.userInteractionEnabled = YES;
    } else {
        [self.resendBtn setTitle:[NSString stringWithFormat:@"%@ %lds", [[WPLanguageUtil sharedManager]localizedStringForKey:@"resend"],_countdownSeconds] forState:UIControlStateNormal];
    }
}

//状态更新
- (void)updateState:(VerificationState)state
{
    self.currentState = state;
    switch (state) {
        case VerificationState_Initial: {
            // 初始状态：输入框空、重发按钮置灰、确认按钮置灰
            self.resendBtn.userInteractionEnabled = (_countdownSeconds <= 0);
            self.confirmBtn.backgroundColor = Color_Theme_131F27_10;
            [self.confirmBtn setTitleColor:Color_Theme_131F27_40 forState:UIControlStateNormal];
            self.confirmBtn.userInteractionEnabled = NO;
            for (UILabel *label in self.codeLabels) {
                label.backgroundColor = Color_White;
            }
            break;
        }
        case VerificationState_Inputting: {
            // 输入中状态：显示已输入内容、重发按钮可点（倒计时结束后）、确认按钮置灰
            self.resendBtn.userInteractionEnabled = (_countdownSeconds <= 0);
            self.confirmBtn.backgroundColor = Color_Theme_131F27_10;
            [self.confirmBtn setTitleColor:Color_Theme_131F27_40 forState:UIControlStateNormal];
            self.confirmBtn.userInteractionEnabled = NO;
            for (UILabel *label in self.codeLabels) {
                label.backgroundColor = Color_Theme_FF4433_10;
            }
            break;
        }
        case VerificationState_Completed: {
            // 输入完成状态：显示完整验证码、重发按钮置灰、确认按钮可点
            self.resendBtn.userInteractionEnabled = NO;
            self.confirmBtn.backgroundColor = Color_Theme_131F27;
            [self.confirmBtn setTitleColor:Color_White forState:UIControlStateNormal];
            self.confirmBtn.userInteractionEnabled = YES;
            for (UILabel *label in self.codeLabels) {
                label.backgroundColor = Color_White;
            }
            break;
        }
    }
}

#pragma mark - Setters


#pragma mark - Getters

@end
