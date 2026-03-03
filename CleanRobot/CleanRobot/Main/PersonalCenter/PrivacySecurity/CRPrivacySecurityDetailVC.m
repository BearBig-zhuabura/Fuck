//
//  CRPrivacySecurityDetailVC.m
//  CleanRobot
//
//  Created by YJKJ on 2026/2/9.
//

#import "CRPrivacySecurityDetailVC.h"
#import "CRCommonViews.h"
@interface CRPrivacySecurityDetailVC ()
@property(nonatomic, strong)UILabel *titleLabel;
@property(nonatomic, strong)UILabel *updateTimeLabel;
@property(nonatomic, strong)UILabel *contentLabel;
@end

@implementation CRPrivacySecurityDetailVC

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
        make.left.top.right.equalTo(self.view);
        make.bottom.equalTo(self.view).offset(self.tag == 1001?0:-78);
    }];
    
    UIView *contentView = [[UIView alloc] init];
    [scrollView addSubview:contentView];
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(scrollView);
        make.width.equalTo(scrollView);
    }];
    
    [contentView addSubview:self.titleLabel];
    [contentView addSubview:self.updateTimeLabel];
    [contentView addSubview:self.contentLabel];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [self.updateTimeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [self.contentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.updateTimeLabel.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
        make.bottom.equalTo(contentView).offset(-20);
    }];
    
    if (self.tag != 1001) {
        NSString *opBtnTitle = [[WPLanguageUtil sharedManager]localizedStringForKey:@"revokeUserAgreement"];
        UIColor *textColor = Color_Theme_131F27;
        UIColor *bgColor = Color_White;
        UIColor *borderColor = Color_Theme_131F27_4;
        CGFloat borderWidth = 1.f;
        if (self.tag == 1002) {
            opBtnTitle = [[WPLanguageUtil sharedManager]localizedStringForKey:@"joinTheProgram"];
            textColor = Color_White;
            bgColor = Color_Theme_131F27;
            borderColor = Color_Clear;
            borderWidth = 0;
        }
        UIButton *opBtn = [CRCommonViews createOpButtonWithTitle:opBtnTitle titleColor:textColor titleFont:PoppinsFontRegular(FontSize20) bgColor:bgColor radius:34.f borderWidth:borderWidth borderColor:borderColor];
        [opBtn addTarget:self action:@selector(opClick) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:opBtn];
        [opBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
            make.left.equalTo(self.view).offset(20);
            make.right.equalTo(self.view).offset(-20);
            make.height.offset(68);
        }];
    }
    
    
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)opClick
{
    
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UILabel*)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = [CRCommonViews createTitleLabelWithText:@"Bluetanix App Privacy Notice" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize24)];
        _titleLabel.numberOfLines = 0;
    }
    return _titleLabel;
}

- (UILabel*)updateTimeLabel
{
    if (!_updateTimeLabel) {
        _updateTimeLabel = [CRCommonViews createTitleLabelWithText:@"Last Updated Date: May 28, 2025" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize14)];
        _updateTimeLabel.numberOfLines = 0;
    }
    return _updateTimeLabel;
}

- (UILabel*)contentLabel
{
    if (!_contentLabel) {
        _contentLabel = [CRCommonViews createTitleLabelWithText:@"This AIPER APP Privacy Notice (the ' Notice ') explains how we collect, use and more generally process your personal data in connection with your relationship with us when you use our mobile application (the ' App ') to control and administer the products paired to your App account (the ' Machine ') and enjoy other related services offered by us (collectively, the ' Services ').The Services are provided or controlled by the following entities and their affiliates (i) Aiper Intelligent, LLC (located at 2700 CUMBERLAND PKWY SE SUITE 350 ATLANTA GA 30339 US) if you are accessing the Services from the countries inside North America or South America; or (ii) AIPER INTELLIGENT SARL (located at 24 Avenue du Prado 13006 Marseille 6e Arrondissement, France) if you are accessing the Services from the countries inside the EEA, or the United " textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize14)];
        _contentLabel.numberOfLines = 0;
    }
    return _contentLabel;
}

@end
