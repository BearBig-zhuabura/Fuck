//
//  CRRegisterVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/12.
//

#import "CRRegisterVC.h"
#import "CRLoginVC.h"
#import "CRRegionVC.h"
#import "CRVerificationCodeVC.h"
#import "CRPrivacySecurityDetailVC.h"
#import "CRSelectView.h"
#import "CREmailView.h"
#import "CRAgreementView.h"
#import "CRCommonViews.h"

@interface CRRegisterVC ()<CRRegionVCDelegate, CREmailViewDelegate, CRAgreementViewDelegate>
{
    BOOL _isCheck; //勾选协议
    NSString *_region;
    NSInteger _regionId;
    NSString *_emails;
}
@property (nonatomic, strong)CRSelectView *regionView;
@property (nonatomic, strong)CREmailView *emailView;
@property (nonatomic, strong)CRAgreementView *agreementView;
@property (nonatomic, strong)UIButton *nextBtn;
@end

@implementation CRRegisterVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    _region = @"";
    _regionId = 0;
    _emails = @"";
    _isCheck = NO;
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
    
    UILabel *titleLabel = [CRCommonViews createTitleLabelWithText: [[WPLanguageUtil sharedManager]localizedStringForKey:@"create\nanAccount"] textColor:Color_Theme_131F27 textFont:PoppinsFontLight(FontSize40)];
    [contentView addSubview:titleLabel];
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    UILabel *descLabel = [CRCommonViews createTitleLabelWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:@"selectCountry/regionAndEmail"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize16)];
    [contentView addSubview:descLabel];
    [descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLabel.mas_bottom).offset(8);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [contentView addSubview:self.regionView];
    [self.regionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(descLabel.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(64);
    }];
    self.regionView.userInteractionEnabled = YES;
    [self.regionView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(selectRegion)]];
    
    // 邮箱
    [contentView addSubview:self.emailView];
    [self.emailView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.regionView.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    // 协议勾选区域
    [contentView addSubview:self.agreementView];
    [self.agreementView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.emailView.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(44);
    }];
    
    // Next按钮
    UIButton *nextBtn = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"next"] titleColor:Color_Theme_131F27_40 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27_10 radius:34.f borderWidth:0 borderColor:Color_Theme_131F27_10];
    [nextBtn addTarget:self action:@selector(nextClick) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:nextBtn];
    self.nextBtn = nextBtn;
    [nextBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.agreementView.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(68);
    }];
    
    // 已有账号提示
    UILabel *loginLabel = [CRCommonViews createCanTapLabelWithText: [NSString stringWithFormat:@"%@%@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"haveAccount"],[[WPLanguageUtil sharedManager]localizedStringForKey:@"login"]] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    [loginLabel wp_setClickableTextStyleWithColor:Color_Theme_131F27
                                                 font:PoppinsFontSemiBold(FontSize12)
                                           isUnderline:YES];
    [loginLabel wp_addClickableTexts:@[[[WPLanguageUtil sharedManager]localizedStringForKey:@"login"]] clickBlock:^(UILabel *label, NSString *tapText, NSRange range) {
        if ([tapText isEqualToString:[[WPLanguageUtil sharedManager]localizedStringForKey:@"login"]]) {
            if ([self.sourcePage isEqualToString:@"login"]) {
                [self.navigationController popViewControllerAnimated:YES];
            }else{
                [self.navigationController pushViewController:[CRLoginVC new] animated:YES];
            }
        }
    }];
    [contentView addSubview:loginLabel];
    [loginLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(nextBtn.mas_bottom).offset(20);
        make.bottom.equalTo(contentView.mas_bottom).offset(-20);
        make.centerX.equalTo(contentView);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate

#pragma CRRegionVCDelegate
- (void)crRegionVCDelegateWithRegion:(NSString *)region regionId:(NSInteger)regionId
{
    _region = region;
    _regionId = regionId;
    [self.regionView configViewWithText:_region];
    [self updateBtnStates];
}

#pragma CREmailViewDelegate
-(void)crEmailViewDelegateWithText:(NSString *)text isValid:(BOOL)isValid
{
    _emails = text;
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
- (void)selectRegion
{
    CRRegionVC *regionVC= [CRRegionVC new];
    regionVC.titleKey = @"selectCountryRegion";
    regionVC.selRegionId = _regionId;
    regionVC.delegate = self;
    [self.navigationController pushViewController:regionVC animated:YES];
}

- (void)nextClick
{
    CRVerificationCodeVC *vc = [CRVerificationCodeVC new];
    vc.sourcePage = @"register";
    vc.emails = _emails;
    vc.regionId = _regionId;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods
- (void)updateBtnStates
{
    if ([_emails isEqualToString:@""] || [_region isEqualToString:@""] || !_isCheck) {
        self.nextBtn.backgroundColor = Color_Theme_131F27_10;
        [self.nextBtn setTitleColor:Color_Theme_131F27_40 forState:UIControlStateNormal];
        self.nextBtn.userInteractionEnabled = NO;
    }else{
        self.emailView.backgroundColor = Color_White;
        self.nextBtn.backgroundColor = Color_Theme_131F27;
        [self.nextBtn setTitleColor:Color_White forState:UIControlStateNormal];
        self.nextBtn.userInteractionEnabled = YES;
    }
}


#pragma mark - Setters


#pragma mark - Getters
- (CRSelectView*)regionView
{
    if (!_regionView) {
        _regionView = [[CRSelectView alloc] initWithFrame:CGRectZero];
        [_regionView configViewWithText:_region];
    }
    return _regionView;
}
- (CREmailView*)emailView
{
    if (!_emailView) {
        _emailView = [[CREmailView alloc] initWithFrame:CGRectZero];
        _emailView.delegate = self;
        if (WPStrIsNotEmpty(self.email) && [self.sourcePage isEqualToString:@"login"]) {
            _emails = self.email;
            [_emailView configViewWithText:self.email];
        }
    }
    return _emailView;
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
