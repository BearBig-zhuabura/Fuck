//
//  CRRobotsVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import "CRRobotsVC.h"
#import "CRConnectDeviceVC.h"
#import "CRDeviceInfoVC.h"
#import "CRCommonViews.h"
#import "CRDevicesView.h"

#import "WPBluetoothUtil.h"
@interface CRRobotsVC ()<CRDevicesViewDelegate>
@property(nonatomic, strong)CRDevicesView *devicesView;
@end

@implementation CRRobotsVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    [self setSubView];
    self.isNavBarHidden = YES;
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIView *topView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:topView];
    [topView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(60);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(20);
        make.left.right.equalTo(self.view);
    }];
    UIView *tlView = [CRCommonViews createCircleViewWithBgColor:Color_White radius:30.f];
    UIButton *alarmBtn = [CRCommonViews createCircleBtnWithIcon:@"alarm_normal" bgColor:Color_White radius:30.f];
    [alarmBtn addTarget:self action:@selector(alarmClick) forControlEvents:UIControlEventTouchUpInside];
    UIButton *addBtn = [CRCommonViews createCircleBtnWithIcon:@"add" bgColor:Color_White radius:30.f];
    [addBtn addTarget:self action:@selector(addClick) forControlEvents:UIControlEventTouchUpInside];
    [topView addSubview:tlView];
    [topView addSubview:alarmBtn];
    [topView addSubview:addBtn];
    
    [addBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(topView).offset(-26);
        make.width.height.offset(60);
        make.centerY.equalTo(topView.mas_centerY);
    }];
    
    [alarmBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(addBtn.mas_left).offset(-20);
        make.width.height.offset(60);
        make.centerY.equalTo(topView.mas_centerY);
    }];
    
    [tlView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(topView).offset(26);
        make.height.offset(60);
        make.centerY.equalTo(topView.mas_centerY);
        make.right.equalTo(alarmBtn.mas_left).offset(-20);
    }];
    
    
    [self.view addSubview:self.devicesView];
    [self.devicesView configViewWithData:@[@{@"title": @"1"},@{@"title": @"1"}]];
    [self.devicesView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topView.mas_bottom).offset(36);
        make.left.right.equalTo(self.view).inset(10);
        make.height.offset(498);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate
#pragma CRDevicesViewDelegate
- (void)crDevicesViewDelegateWithDeviceName:(NSString *)deviceName deviceId:(NSString *)deviceId
{
    CRDeviceInfoVC *infoVC = [CRDeviceInfoVC new];
    infoVC.deviceName = deviceName;
    infoVC.deviceId = deviceId;
    [self.navigationController pushViewController:infoVC animated:YES];
}

#pragma mark - Event Response
- (void)alarmClick
{
    [MBProgressHUD showWarning:@"Murky Water Cleaning cycle complete: Please empty the dust bag"];
}

- (void)addClick
{
    [self.navigationController pushViewController:[CRConnectDeviceVC new] animated:YES];
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (CRDevicesView*)devicesView
{
    if (!_devicesView) {
        _devicesView = [[CRDevicesView alloc] initWithFrame:CGRectZero];
        _devicesView.delegate = self;
    }
    return _devicesView;
}

@end
