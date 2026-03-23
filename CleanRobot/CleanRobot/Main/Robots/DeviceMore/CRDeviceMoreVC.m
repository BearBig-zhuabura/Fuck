//
//  CRDeviceMoreVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/29.
//

#import "CRDeviceMoreVC.h"
#import "CRModifyTextVC.h"
#import "CRTaskRecordVC.h"
#import "CRModeInfoVC.h"
#import "CRRetrievalSetVC.h"
#import "CRConsumableMgmtVC.h"
#import "CRAccessoriesVC.h"
#import "CRDeviceBaseInfoVC.h"
#import "CRNetworkConfigurationVC.h"
#import "CRFirmwareUpdateVC.h"
#import "CRDeviceVersionVC.h"
#import "CRCommonViews.h"
#import "CRDeviceInfoView.h"
#import "CRDeviceWorkTimeAndAreaView.h"
#import "CRDeviceItemsView.h"
#import "CRDeviceModel.h"
#import "CRUserApiManager.h"
#import "WPMQTTClientUtil.h"
#import "WPCommandUtil.h"
@interface CRDeviceMoreVC ()<CRDeviceInfoViewDelegate,CRDeviceItemsViewDelegate>
@property(nonatomic, strong)CRDeviceInfoView *deviceInfoView;
@property(nonatomic, strong)CRDeviceWorkTimeAndAreaView *timeAndAreaView;
@property(nonatomic, strong)CRDeviceItemsView *deviceItemsView;
@property(nonatomic, strong)NSArray *mData;
@end

@implementation CRDeviceMoreVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"more"];
    [self setSubView];
    [self getDeviceInfo];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIScrollView *scrollView = [[UIScrollView alloc] init];
    scrollView.showsVerticalScrollIndicator = NO;
    [self.view addSubview:scrollView];
    
    [scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.left.right.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom).offset(-80);
    }];
    
    UIView *contentView = [[UIView alloc] init];
    [scrollView addSubview:contentView];
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(scrollView);
        make.width.equalTo(scrollView);
    }];
    
    [contentView addSubview:self.deviceInfoView];
    [self.deviceInfoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(12);
        make.left.right.equalTo(contentView);
    }];
    
    [contentView addSubview:self.timeAndAreaView];
    [self.timeAndAreaView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.deviceInfoView.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
    }];
    
    [contentView addSubview:self.deviceItemsView];
    [self.deviceItemsView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.timeAndAreaView.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
        make.bottom.equalTo(contentView).offset(-88);
        make.height.offset(612);
    }];
    
    
    UIButton *opBtn = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"unbindDevice"] titleColor:Color_Theme_FF4433 titleFont:PoppinsFontRegular(20) bgColor:Color_Clear radius:34.f borderWidth:1.f borderColor:Color_Theme_FF4433];
    [opBtn addTarget:self action:@selector(opClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:opBtn];
    [opBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.offset(68);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate

#pragma CRDeviceInfoViewDelegate
- (void)crDeviceInfoViewDelegateEditClick
{
    CRModifyTextVC *vc = [CRModifyTextVC new];
    vc.titleKey = @"modifyProductName";
    vc.text = self.model.deviceName;
    vc.textTitle = [[WPLanguageUtil sharedManager] localizedStringForKey:@"productName"];
    vc.textLength = 20;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma CRDeviceItemsViewDelegate
- (void)crDeviceItemsViewDelegateClick:(NSInteger)tag
{
    if (tag == 1000) {
        CRRetrievalSetVC *vc = [CRRetrievalSetVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }else if(tag == 1001) {
        [MBProgressHUD showTips:[[WPLanguageUtil sharedManager] localizedStringForKey:@"developmentTips"]];
    }else if(tag == 1002) {
        CRModeInfoVC *vc = [CRModeInfoVC new];
        vc.model = self.model;
        [self.navigationController pushViewController:vc animated:YES];
    }else if(tag == 1003) {
        CRDeviceBaseInfoVC *vc = [CRDeviceBaseInfoVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }else if(tag == 1004) {
        CRAccessoriesVC *vc = [CRAccessoriesVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }else if(tag == 1005) {
        CRNetworkConfigurationVC *vc = [CRNetworkConfigurationVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }else if(tag == 1007) {
        CRFirmwareUpdateVC *vc = [CRFirmwareUpdateVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }else if(tag == 1009) {
        CRConsumableMgmtVC *vc = [CRConsumableMgmtVC new];
        vc.model = self.model;
        [self.navigationController pushViewController:vc animated:YES];
    }
}

- (void)crDeviceItemsViewDelegate5Click:(NSInteger)tag
{
    CRDeviceVersionVC *vc = [CRDeviceVersionVC new];
    vc.model = self.model;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - Event Response

- (void)taskRecordTap:(UITapGestureRecognizer*)sender
{
    CRTaskRecordVC *vc = [CRTaskRecordVC new];
    vc.model = self.model;
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)opClick
{
    [WPAlertView alertWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"unBindTips"] message:[[WPLanguageUtil sharedManager]localizedStringForKey:@"sureUnbindDevice"] primaryButtonTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"confirm"] secondaryButtonTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"cancel"] primaryAction:^{
        [self unBindDevice];
    } secondaryAction:^{
        
    }];
}

#pragma mark - Network Requests
///获取设备信息
- (void)getDeviceInfo
{
    [WPCommandUtil getDeviceBaseInfoWithDeviceId:self.model.deviceId result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令DEV的返回数据：%@",result);
        if (result[@"DEV"]) {
            [self updateDBWithData:result[@"DEV"]];
        }
    }];
}

- (void)unBindDevice
{
    NSDictionary *params = @{@"did": [NSString stringWithFormat:@"%@",self.model.deviceId]};
    [CRUserApiManager doUnbindBluetoothDeviceWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            [self closeBluetooth];
            [self closeMQTT];
            [self deleteDevice];
            [MBProgressHUD showTips: [[WPLanguageUtil sharedManager]localizedStringForKey:@"unBind"]];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self.navigationController popToRootViewControllerAnimated:YES];
            });
        }
    }];
}

#pragma mark - Public Methods


#pragma mark - Private Methods
///更新本地数据库
- (void)updateDBWithData:(NSDictionary*)data
{
    NSArray *macs = data[@"mac"]?:@[@"", @""];
    NSString *mcu_ver = data[@"mcu_ver"]?:@"";
    NSString *ver = data[@"ver"]?:@"";
    
    if (macs.count > 0) {
        self.model.deviceMacAddress = macs[0];
    }
    self.model.hardwareVersion = ver;
    self.model.version = mcu_ver;
    [[WPFMDBUtil sharedManager] manualUpdateDBDeviceData:self.model];
}

/// 断开蓝牙的所有连接
- (void)closeBluetooth
{
    [WPCommandUtil disconnectBluetooth];
}

/// 取消订阅这个设备的信息
- (void)closeMQTT
{
    NSString *stopic = [NSString stringWithFormat:@"/status/%@/%@/cn/",self.model.deviceId,self.model.userCode];
    NSString *rtopic = [NSString stringWithFormat:@"/result/%@/%@/cn/",self.model.deviceId,self.model.userCode];
    [[WPMQTTClientUtil sharedClient] unsubscribeTopic:stopic];
    [[WPMQTTClientUtil sharedClient] unsubscribeTopic:rtopic];
}

/// 数据库删除该设备
- (void)deleteDevice
{
    [[WPFMDBUtil sharedManager] deleteDeviceWithId:self.model.deviceId];
}

#pragma mark - Setters


#pragma mark - Getters
- (CRDeviceInfoView*)deviceInfoView
{
    if (!_deviceInfoView) {
        _deviceInfoView = [[CRDeviceInfoView alloc] initWithFrame:CGRectZero];
        [_deviceInfoView configViewWithModel:self.model];
        _deviceInfoView.delegate = self;
    }
    return _deviceInfoView;
}

- (CRDeviceWorkTimeAndAreaView*)timeAndAreaView
{
    if (!_timeAndAreaView) {
        _timeAndAreaView = [[CRDeviceWorkTimeAndAreaView alloc] initWithFrame:CGRectZero bgColor:Color_White isHiddenRight:NO];
        _timeAndAreaView.userInteractionEnabled = YES;
        
        [_timeAndAreaView addGestureRecognizer: [[UITapGestureRecognizer alloc] initWithTarget: self action:@selector(taskRecordTap:)]];
    }
    return _timeAndAreaView;
}

- (CRDeviceItemsView*)deviceItemsView
{
    if (!_deviceItemsView) {
        _deviceItemsView = [[CRDeviceItemsView alloc] initWithFrame:CGRectZero];
        _deviceItemsView.delegate = self;
    }
    return _deviceItemsView;
}

@end
