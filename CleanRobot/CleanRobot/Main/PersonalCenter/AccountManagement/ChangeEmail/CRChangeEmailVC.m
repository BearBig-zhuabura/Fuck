//
//  CRChangeEmailVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import "CRChangeEmailVC.h"
#import "CRVerificationCodeVC.h"
#import "CRCommonViews.h"
#import "CREmailView.h"
@interface CRChangeEmailVC ()<CREmailViewDelegate>
{
    NSString *_emails;
    BOOL _isVaild;
}
@property (nonatomic, strong)CREmailView *emailView;
@property (nonatomic, strong)UIButton *nextBtn;

@end

@implementation CRChangeEmailVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"changeEmail"];
    _emails = @"";
    _isVaild = NO;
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
    
    // 标题
    UILabel *titleLabel = [CRCommonViews createTitleLabelWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:@"newEmail"] textColor:Color_Theme_131F27 textFont:PoppinsFontLight(FontSize40)];
    [contentView addSubview:titleLabel];
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    UILabel *descLabel = [CRCommonViews createDescLabelWithText:[NSString stringWithFormat:@"%@\n%@\n%@", [[WPLanguageUtil sharedManager] localizedStringForKey:@"currentBoundEmail"], self.email, [[WPLanguageUtil sharedManager] localizedStringForKey:@"toChangeEmail"]] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize16) specialText:self.email specialTextColor:Color_Theme_131F27 specialTextFont:PoppinsFontRegular(FontSize16)];
    [contentView addSubview:descLabel];
    [descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLabel.mas_bottom).offset(8);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    // 邮箱输入框
    [contentView addSubview:self.emailView];
    [self.emailView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(descLabel.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    // Next按钮
    self.nextBtn = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"next"] titleColor:Color_Theme_131F27_40 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27_10 radius:34.f borderWidth:0 borderColor:Color_Theme_131F27_10];
    [self.nextBtn addTarget:self action:@selector(nextClick) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:self.nextBtn];
    [self.nextBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.emailView.mas_bottom).offset(20);
        make.bottom.equalTo(contentView).offset(-20);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(68);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate
#pragma -CREmailViewDelegate
- (void)crEmailViewDelegateWithText:(NSString *)text isValid:(BOOL)isValid
{
    _emails = text;
    _isVaild = isValid;
    [self updateBtnStates:isValid];
}


#pragma mark - Event Response
- (void)nextClick
{
    CRVerificationCodeVC *vc = [CRVerificationCodeVC new];
    vc.sourcePage = @"changeEmail";
    vc.emails = _emails;
    vc.nickName = self.nickName;
    vc.regionId = self.regionId;
    vc.avatar = self.avatar;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods
- (void)updateBtnStates:(BOOL)isValid
{
    if (isValid) {
        [self.nextBtn setBackgroundColor:Color_Theme_131F27];
        [self.nextBtn setTitleColor:Color_White forState:UIControlStateNormal];
        self.nextBtn.userInteractionEnabled = YES;
    }else{
        [self.nextBtn setBackgroundColor:Color_Theme_131F27_10];
        [self.nextBtn setTitleColor:Color_Theme_131F27_40 forState:UIControlStateNormal];
        self.nextBtn.userInteractionEnabled = NO;
    }
}

#pragma mark - Setters
- (CREmailView*)emailView
{
    if (!_emailView) {
        _emailView = [[CREmailView alloc] initWithFrame:CGRectZero];
        _emailView.delegate = self;
    }
    return _emailView;
}

#pragma mark - Getters


@end
