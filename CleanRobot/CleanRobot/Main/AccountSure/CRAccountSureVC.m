//
//  CRCreateAccountVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#import "CRAccountSureVC.h"
#import "CRRegisterVC.h"
#import "CRLoginVC.h"
#import "WPKeyWindowManager.h"
@interface CRAccountSureVC ()

@end

@implementation CRAccountSureVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.isNavBarHidden = YES;
    self.view.backgroundColor = Color_MainBg2;
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIView *sView = [[UIView alloc]initWithFrame:CGRectZero];
    sView.backgroundColor = Color_White;
    sView.layer.cornerRadius = 40.f;
    sView.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
    sView.layer.masksToBounds = YES;
    [self.view addSubview:sView];
    
    [sView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.trailing.bottom.equalTo(self.view);
        make.height.offset(518);
    }];
    
    UIImageView *logoImgV = [[UIImageView alloc]initWithImage:Image(@"logo")];
    [sView addSubview:logoImgV];
    [logoImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(sView).offset(105);
        make.centerX.equalTo(sView.mas_centerX);
    }];
    
    UILabel *betaLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    betaLabel.text = @"beta";
    betaLabel.font = PoppinsFontRegular(FontSize12);
    betaLabel.layer.borderWidth = 1.f;
    betaLabel.layer.borderColor = Color_Theme_131F27_10 .CGColor;
    betaLabel.layer.cornerRadius = 11.f;
    betaLabel.layer.masksToBounds = YES;
    betaLabel.textAlignment = NSTextAlignmentCenter;
    [sView addSubview: betaLabel];
    
    [betaLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(logoImgV.mas_bottom).offset(13);
        make.centerX.equalTo(sView.mas_centerX);
        make.width.offset(60);
        make.height.offset(22);
    }];
    
    UIButton *createAccountBtn = [[UIButton alloc]initWithFrame:CGRectZero];
    [createAccountBtn addTarget:self action:@selector(createAccountClick) forControlEvents:UIControlEventTouchUpInside];
    [createAccountBtn setBackgroundColor:Color_Theme_131F27];
    [createAccountBtn setTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"createAnAccount"] forState:UIControlStateNormal];
    [createAccountBtn setTitleColor:Color_White forState:UIControlStateNormal];
    createAccountBtn.titleLabel.font = PoppinsFontRegular(FontSize20);
    createAccountBtn.layer.cornerRadius = 34.f;
    createAccountBtn.layer.masksToBounds = YES;
    [sView addSubview:createAccountBtn];

    [createAccountBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(290);
        make.height.offset(68);
        make.centerX.equalTo(sView.mas_centerX);
        make.top.equalTo(betaLabel.mas_bottom).offset(74);
    }];
    
    
    UIButton *loginBtn = [[UIButton alloc]initWithFrame:CGRectZero];
    [loginBtn addTarget:self action:@selector(loginClick) forControlEvents:UIControlEventTouchUpInside];
    [loginBtn setTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"login"] forState:UIControlStateNormal];
    [loginBtn setTitleColor:Color_Theme_131F27 forState:UIControlStateNormal];
    loginBtn.titleLabel.font = PoppinsFontRegular(FontSize20);
    loginBtn.layer.cornerRadius = 34.f;
    loginBtn.layer.masksToBounds = YES;
    loginBtn.layer.borderWidth = 1.f;
    loginBtn.layer.borderColor = Color_Theme_131F27_10.CGColor;
    [sView addSubview:loginBtn];

    [loginBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(290);
        make.height.offset(68);
        make.centerX.equalTo(sView.mas_centerX);
        make.top.equalTo(createAccountBtn.mas_bottom).offset(16);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)createAccountClick
{
    [self.navigationController pushViewController:[CRRegisterVC new] animated:YES];
}

- (void)loginClick
{
    NSString *token = WPGetUserDefaults(WP_Token);
    if (WPStrIsNotEmpty(token)) {
        [[WPKeyWindowManager sharedWindow] showTabBarView];
    }else{
        [self.navigationController pushViewController:[CRLoginVC new] animated:YES];
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters


@end
