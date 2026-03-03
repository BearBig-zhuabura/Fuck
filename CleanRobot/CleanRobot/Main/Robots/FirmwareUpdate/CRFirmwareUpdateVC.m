//
//  CRFirmwareUpdateVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import "CRFirmwareUpdateVC.h"
#import "CRCommonViews.h"

@interface CRFirmwareUpdateVC ()
@property(nonatomic, strong)UISwitch *switchBtn;
@property(nonatomic, strong)UIImageView *deviceImgv;
@property(nonatomic, strong)UILabel *nameLabel;
@property(nonatomic, strong)UILabel *tipLabel;
@property(nonatomic, strong)UILabel *versionLabel;
@end

@implementation CRFirmwareUpdateVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"firmwareUpdate"];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIView *topView = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
    UILabel *titleLabel = [CRCommonViews createTitleLabelWithText: [[WPLanguageUtil sharedManager]localizedStringForKey:@"automaticUpdate"] textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    
    [self.view addSubview:topView];
    [topView addSubview:titleLabel];
    [topView addSubview:self.switchBtn];
    
    [topView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(64);
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
    }];
    
    [self.switchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(topView).offset(-16);
        make.centerY.equalTo(topView);
        make.height.offset(24);
        make.width.offset(60);
    }];
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(topView).offset(16);
        make.right.equalTo(self.switchBtn.mas_left).offset(-10);
        make.centerY.equalTo(topView);
    }];
    
    [self.view addSubview:self.deviceImgv];
    [self.deviceImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(222);
        make.top.equalTo(topView.mas_bottom).offset(40);
        make.centerX.equalTo(self.view);
    }];
    
    [self.view addSubview:self.nameLabel];
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.deviceImgv.mas_bottom).offset(12);
        make.left.right.equalTo(self.view).inset(20);
    }];
    
    [self.view addSubview:self.tipLabel];
    [self.tipLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nameLabel.mas_bottom).offset(12);
        make.left.right.equalTo(self.view).inset(20);
    }];
    
    [self.view addSubview:self.versionLabel];
    [self.versionLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tipLabel.mas_bottom).offset(12);
        make.left.right.equalTo(self.view).inset(20);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UISwitch*)switchBtn
{
    if (!_switchBtn) {
        _switchBtn = [[UISwitch alloc] initWithFrame:CGRectZero];
        _switchBtn.onTintColor = Color_Theme_3C411A;
        _switchBtn.thumbTintColor = Color_Theme_131F27_10;
    }
    return _switchBtn;
}

- (UIImageView*)deviceImgv
{
    if (!_deviceImgv) {
        _deviceImgv = [[UIImageView alloc] initWithImage:Image(@"robot1")];
    }
    return _deviceImgv;
}

- (UILabel*)nameLabel
{
    if (!_nameLabel) {
        _nameLabel = [CRCommonViews createTitleLabelWithText:@"Product Name" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize16)];
        _nameLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _nameLabel;
}

- (UILabel*)tipLabel
{
    if (!_tipLabel) {
        _tipLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"uptoDate"] textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize20)];
        _tipLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _tipLabel;
}

- (UILabel*)versionLabel
{
    if (!_versionLabel) {
        _versionLabel = [CRCommonViews createTitleLabelWithText:[NSString stringWithFormat:@"%@ V1.1.0",[[WPLanguageUtil sharedManager] localizedStringForKey:@"currentVersion"]] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize16)];
        _versionLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _versionLabel;
}


@end
