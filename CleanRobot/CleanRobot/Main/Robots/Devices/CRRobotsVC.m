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
#import "CRDevicesEmptyView.h"
#import "WPMQTTClientUtil.h"
#import "CRUserApiManager.h"
#import "CRDeviceItemModel.h"
#import "CRUserInfoModel.h"
#import "CRDeviceModel.h"
@interface CRRobotsVC ()<CRDevicesEmptyViewDelegate,CRDevicesViewDelegate>
{
    NSInteger _mqttConnetState;
}
@property(nonatomic, strong)CRUserInfoModel *userInfoModel;
@property(nonatomic, strong)CRDevicesEmptyView *devicesEmptyView;
@property(nonatomic, strong)CRDevicesView *devicesView;
@property(nonatomic, strong)NSMutableArray *mData;
@property(nonatomic, strong)WPMQTTClientUtil *mqttUtil;
@end

@implementation CRRobotsVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.isNavBarHidden = YES;
    _mqttConnetState = WPOCMQTTConnectStateDisconnected;
    [self setSubView];
    [self getUserData];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    [self getLocalData];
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
    UIButton *addBtn = [CRCommonViews createCircleBtnWithIcon:@"plus" bgColor:Color_White radius:30.f];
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
    
    [self.view addSubview:self.devicesEmptyView];
    [self.devicesEmptyView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topView.mas_bottom).offset(64);
        make.left.right.equalTo(self.view).inset(10);
        make.height.offset(382);
    }];
    
    
    [self.view addSubview:self.devicesView];
    [self.devicesView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topView.mas_bottom).offset(36);
        make.left.right.equalTo(self.view).inset(10);
        make.height.offset(498);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate
#pragma CRDevicesEmptyViewDelegate
- (void)crDevicesEmptyViewDelegateAddClick
{
    [self.navigationController pushViewController:[CRConnectDeviceVC new] animated:YES];
}


#pragma CRDevicesViewDelegate
- (void)crDevicesViewDelegateWithModel:(CRDeviceModel *)model
{
    CRDeviceInfoVC *vc = [CRDeviceInfoVC new];
    vc.model = model;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - Event Response
- (void)alarmClick
{
    [MBProgressHUD showWarning:[[WPLanguageUtil sharedManager]localizedStringForKey:@"murkyWaterCleaningcomplete"]];
}

- (void)addClick
{
    [self.navigationController pushViewController:[CRConnectDeviceVC new] animated:YES];
}

#pragma mark - Network Requests
///获取用户信息
- (void)getUserData
{
    [CRUserApiManager doGetMartUserInfoWithResult:^(NSDictionary * _Nonnull data, NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            self.userInfoModel = [CRUserInfoModel mj_objectWithKeyValues:data];
            WPSetUserDefaults(self.userInfoModel.UserCode, WP_UserCode);
            [self initWPMQTTClient];
        }
    }];
}

///获取本地数据库数据
- (void)getLocalData
{
    WPFMDBUtil *db = [WPFMDBUtil sharedManager];
    NSArray *deviceData = [db getAllDevices];
    ///如果本地没有数据获取网络数据
    if (deviceData.count == 0) {
        [self getNetData];
    }else{
        self.devicesEmptyView.hidden = YES;
        self.devicesView.hidden = NO;
        [self.mData removeAllObjects];
        [self.mData addObjectsFromArray:deviceData];
        [self.devicesView configViewWithData:self.mData];
        if (self->_mqttConnetState == WPOCMQTTConnected) {
            [self subscribeTopic];
        }
    }
}

///获取绑定的设备
- (void)getNetData
{
    [CRUserApiManager doGetBindListByMartUserIDResult:^(NSArray * _Nonnull data, NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"] && WPArrIsNotEmpty(data)) {
            NSArray *tempArr = [CRDeviceItemModel mj_objectArrayWithKeyValuesArray:data];
            [self netDataToLocalDBWithData:tempArr];
            self.devicesEmptyView.hidden = YES;
            self.devicesView.hidden = NO;
        }else{
            self.devicesEmptyView.hidden = NO;
            self.devicesView.hidden = YES;
        }
    }];
}

///初始化mqtt
- (void)initWPMQTTClient
{
    self.mqttUtil = [WPMQTTClientUtil sharedClient];
    WPWeakSelf(self);
    self.mqttUtil.onStateChanged = ^(WPOCMQTTConnectState state) {
        self->_mqttConnetState = state;
        if (state == WPOCMQTTConnected) {
            [weakself subscribeTopic];
        }
    };
    [self.mqttUtil connect];
}

///订阅每个设备的topic
- (void)subscribeTopic
{
    for (CRDeviceModel *model in self.mData) {
        NSString *stopic = [NSString stringWithFormat:@"/status/%@/%@/cn/",model.deviceId,self.userInfoModel.UserCode];
        NSString *rtopic = [NSString stringWithFormat:@"/result/%@/%@/cn/",model.deviceId,self.userInfoModel.UserCode];
        
        [self.mqttUtil subscribeTopic:stopic qos:WPMQTTQoSLevelAtMostOnce];
        [self.mqttUtil subscribeTopic:rtopic qos:WPMQTTQoSLevelAtMostOnce];
        
        WPWeakSelf(self);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            NSString *ctopic = [NSString stringWithFormat:@"/ctrl/%@/",model.deviceId];
            [weakself.mqttUtil publishRTCCheckTimeMessageToTopic:ctopic];
        });
    }
}

#pragma mark - Public Methods


#pragma mark - Private Methods
///将当前用户绑定的数据写入到本地数据库
- (void)netDataToLocalDBWithData:(NSArray*)data
{
    [self.mData removeAllObjects];
    
    for (CRDeviceItemModel *model in data) {
        CRDeviceModel *device = [[CRDeviceModel alloc] init];
        device.deviceName = model.DeviceName;
        device.deviceImage = @"";
        device.deviceMacAddress = model.MacAddress;
        device.deviceSN = model.BluetoothSN;
        device.deviceId = model.BluetoothDid;
        device.mqttUrl = @"124.71.207.93:8883";
        device.wifiName = @"";
        device.wifiRssi = 0;
        device.onlineStatus = 0;
        device.battery = 0;
        device.deviceType = model.DeviceType;
        device.notificationFlag = 0;
        device.status = 0;
        device.mode = 0;
        device.cleanMode = 0;
        device.outletPoints = @"0,0";
        device.waitTime = @"";
        device.runTime = @"";
        device.runArea = 0;
        device.hardwareVersion = @"1.0.0";
        device.version = @"1.0.0";
        device.userCode = self.userInfoModel.UserCode;
        device.updateTime = [NSDate currentTimes];
        [self.mData addObject:device];
        ///写入数据库
        [[WPFMDBUtil sharedManager] recordLatestDeviceData:device];
    }
    
    [self.devicesView configViewWithData:self.mData];
    if (self->_mqttConnetState == WPOCMQTTConnected) {
        [self subscribeTopic];
    }
}

#pragma mark - Setters


#pragma mark - Getters

- (CRDevicesEmptyView*)devicesEmptyView
{
    if (!_devicesEmptyView) {
        _devicesEmptyView =[[CRDevicesEmptyView alloc] initWithFrame:CGRectZero];
        _devicesEmptyView.delegate = self;
    }
    return _devicesEmptyView;
}

- (CRDevicesView*)devicesView
{
    if (!_devicesView) {
        _devicesView = [[CRDevicesView alloc] initWithFrame:CGRectZero];
        _devicesView.hidden = YES;
        _devicesView.delegate = self;
    }
    return _devicesView;
}

- (NSMutableArray*)mData
{
    if (!_mData) {
        _mData = [NSMutableArray array];
    }
    return _mData;
}

@end
