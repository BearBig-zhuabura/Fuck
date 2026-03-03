//
//  CRChangePasswordVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import "CRChangePasswordVC.h"
#import "CRVerificationCodeVC.h"
#import "CRCommonViews.h"
@interface CRChangePasswordVC ()
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UIButton *sendBtn;
@end

@implementation CRChangePasswordVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"changePassword"];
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
    self.titleLabel = [CRCommonViews createTitleLabelWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:@"accountVerification"] textColor:Color_Theme_131F27 textFont:PoppinsFontLight(40)];
    [contentView addSubview:self.titleLabel];
    
    //描述文本
    self.descLabel = [CRCommonViews createDescLabelWithText:[NSString stringWithFormat:@"%@\n%@",[[WPLanguageUtil sharedManager] localizedStringForKey:@"tapSentCodeToEmail"],self.email] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize16) specialText:self.email specialTextColor:Color_Theme_131F27 specialTextFont:PoppinsFontRegular(FontSize16)];
    [self.descLabel wp_addClickableTexts:@[self.email] clickBlock:^(UILabel *label, NSString *tapText, NSRange range) {
        if ([tapText isEqualToString:self.email]) {
            [self sendClick];
        }
    }];
    
    [contentView addSubview:self.descLabel];
    
    
    //确认按钮
    self.sendBtn = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"send"] titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Clear];
    [self.sendBtn addTarget:self action:@selector(sendClick) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:self.sendBtn];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(8);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [self.sendBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.descLabel.mas_bottom).offset(20);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(68);
        make.bottom.equalTo(contentView.mas_bottom).offset(-20);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)sendClick
{
    CRVerificationCodeVC *vc = [CRVerificationCodeVC new];
    vc.sourcePage = @"changePassword";
    vc.emails = self.email;
    vc.regionId = self.regionId;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters


@end
