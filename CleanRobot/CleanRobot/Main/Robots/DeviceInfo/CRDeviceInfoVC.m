//
//  CRDeviceInfoVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import "CRDeviceInfoVC.h"
#import "CRDeviceMoreVC.h"
#import "CRRetrievalSetVC.h"
#import "CRNetworkConfigurationVC.h"

#import "CRDeviceStatesView.h"
#import "CRCommonViews.h"
#import "CRNoMapView.h"
#import "CRModeCardView.h"

#import "WPDynamicDrawView.h"
#import "WPRippleView.h"

#import "CRNewVersionView.h"

#import "CRDeviceModel.h"
#import "WPBluetoothUtil.h"
#import "WPCommandUtil.h"

#import "CRUserApiManager.h"

@interface CRDeviceInfoVC ()<WPBluetoothUtilDelegate, CRModeCardViewDelegate>
{
    CBManagerState _state; //蓝牙状态
    NSTimer *_connetTimer; //连接定时器
    NSInteger _wifiRssiValue; //wifi强度 >0
    BOOL _isAppear;
}
@property(nonatomic, strong)CRDeviceStatesView *statesView;
@property(nonatomic, strong)UIButton *bluetoothBtn;
@property(nonatomic, strong)UIButton *wifiBtn;
@property(nonatomic, strong)UIButton *deviceBtn;
@property(nonatomic, strong)CRNoMapView *noMapView;
@property(nonatomic, strong)WPDynamicDrawView *dynamicDrawView;
@property(nonatomic, strong)CRModeCardView *modeCardView;
@property(nonatomic, strong)WPBluetoothUtil *bluetoothUtil;
@property(nonatomic, strong)NSArray *modes;

@end

@implementation CRDeviceInfoVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = self.model.deviceName;
    self.view.backgroundColor = Color_White;
    _isAppear = YES;
    [self setNav];
    [self setSubView];
    [self initWPBluetoothUtil];
    [self getDeviceCleanPreData];
    [self getLatstData];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    _isAppear = YES;
}

- (void)viewDidDisappear:(BOOL)animated
{
    [super viewDidDisappear:animated];
    _isAppear = NO;
    [self stopConnectTimer];
}

- (void)dealloc
{
    WPLog(@"CRDeviceInfoVC-----dealloc");
    [self disconnectBluetooth];
}

#pragma mark - Layout SubViews
- (void)setNav
{
    UIButton *alarmBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [alarmBtn addTarget:self action:@selector(alarmClick) forControlEvents:UIControlEventTouchUpInside];
    [alarmBtn setImage:Image(@"alarm_normal") forState:UIControlStateNormal];
    [alarmBtn sizeToFit];
    UIBarButtonItem *alarmBar = [[UIBarButtonItem alloc] initWithCustomView:alarmBtn];

    UIBarButtonItem *space = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil];
    space.width = 16;

    UIButton *moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [moreBtn addTarget:self action:@selector(moreClick) forControlEvents:UIControlEventTouchUpInside];
    [moreBtn setImage:Image(@"more") forState:UIControlStateNormal];
    [moreBtn sizeToFit];
    UIBarButtonItem *moreBar = [[UIBarButtonItem alloc] initWithCustomView:moreBtn];
    self.navigationItem.rightBarButtonItems = @[moreBar,space,alarmBar];
}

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
    
    [contentView addSubview:self.statesView];
    [self.statesView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(contentView).offset(20);
        make.top.equalTo(contentView).offset(10);
        make.width.offset(Screen_W - 188);
    }];
    
    UIView *btnView = [[UIView alloc] initWithFrame:CGRectZero];
    [contentView addSubview:btnView];
    [btnView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(48);
        make.width.offset(168);
        make.top.equalTo(contentView).offset(10);
        make.right.equalTo(contentView).inset(20);
    }];
    UIButton *blthBtn = [CRCommonViews createCircleBtnWithIcon:@"bluetooth_connected" bgColor:Color_Clear radius:24.f];
    [blthBtn addTarget:self action:@selector(blthClick) forControlEvents:UIControlEventTouchUpInside];
    UIButton *wifiBtn = [CRCommonViews createCircleBtnWithIcon:@"wifi_connected" bgColor:Color_Clear radius:24.f];
    [wifiBtn addTarget:self action:@selector(wifiClick) forControlEvents:UIControlEventTouchUpInside];
    UIButton *deviceBtn = [CRCommonViews createCircleBtnWithIcon:@"device_connected" bgColor:Color_Clear radius:24.f];
    [deviceBtn addTarget:self action:@selector(deviceClick) forControlEvents:UIControlEventTouchUpInside];
    [btnView addSubview:blthBtn];
    [btnView addSubview:wifiBtn];
    [btnView addSubview:deviceBtn];
    self.bluetoothBtn = blthBtn;
    self.wifiBtn = wifiBtn;
    self.deviceBtn = deviceBtn;
    [deviceBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(btnView);
        make.width.height.offset(48);
        make.centerY.equalTo(btnView.mas_centerY);
    }];
    
    [wifiBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(deviceBtn.mas_left).offset(-12);
        make.width.height.offset(48);
        make.centerY.equalTo(btnView.mas_centerY);
    }];
    
    [blthBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(48);
        make.centerY.equalTo(btnView.mas_centerY);
        make.right.equalTo(wifiBtn.mas_left).offset(-12);
    }];
    
    //无地图view
    [contentView addSubview:self.noMapView];
    [self.noMapView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(self.statesView.mas_bottom).offset(20);
        make.height.offset(400);
        make.bottom.equalTo(contentView).offset(-20);
    }];
    
    //动态画线视图
//    [contentView addSubview:self.dynamicDrawView];
//    [self.dynamicDrawView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.right.equalTo(contentView).inset(20);
//        make.top.equalTo(self.statesView.mas_bottom).offset(20);
//        make.height.offset(400);
//        make.bottom.equalTo(contentView).offset(-20);
//    }];
//    [self drawView];
    
    //滚动切换mode视图
    NSArray *lastPre = @[@(self.model.mode), @(self.model.cleanMode)];
    [self setModeViewWithData: @{
        @"4": self.model.mode == 4? @(self.model.cleanMode): @(1),
        @"1": self.model.mode == 1? @(self.model.cleanMode): @(1),
        @"6": lastPre,
        @"5": self.model.mode == 5? @(self.model.cleanMode): @(5),
        @"0": self.model.mode == 0? @(self.model.cleanMode): @(1),
        @"2": self.model.mode == 2? @(self.model.cleanMode): @(1),
        @"3": self.model.mode == 3? @(self.model.cleanMode): @(1),
        }
    ];
}

/// 设置切换modeview
/// data 清洁偏好设置
- (void)setModeViewWithData:(NSDictionary*)data
{
    if (!_isAppear) {
        return;
    }
    // 如果视图已经存在，先从父视图移除
    if (self.modeCardView) {
        [self.modeCardView removeFromSuperview];
        self.modeCardView = nil;
    }
    
    // 初始化临时数组，复制原始modes数据
    NSMutableArray *tmodes = [NSMutableArray array];
    for (NSDictionary *modeDict in self.modes) {
        [tmodes addObject:[NSMutableDictionary dictionaryWithDictionary:modeDict]];
    }
    
    // 上一次设置的mode 和 cleanMode（key=6）
    NSArray *lastPre = data[@"6"] ?: @[];
    
    // 默认选中第二个
    NSInteger selectIndex = 2;
    if (lastPre.count > 1) {
        // lastPre[0] 是上次选择的mode的value值
        NSInteger lastModeValue = [lastPre[0] integerValue];
        // 遍历modes数组，根据value值找到对应的下标
        for (NSInteger i = 0; i < tmodes.count; i++) {
            NSDictionary *modeDict = tmodes[i];
            NSInteger modeValue = [modeDict[@"value"] integerValue];
            if (modeValue == lastModeValue) {
                selectIndex = i; // 匹配到上次选择的mode下标
                break;
            }
        }
    }
    
    // 遍历tmodes，根据mode的value匹配数据中的key，更新选中索引
    for (NSMutableDictionary *modeDict in tmodes) {
        // 获取当前mode的value值（作为匹配data的key）
        NSInteger modeValue = [modeDict[@"value"] integerValue];
        // 从data中获取对应key的数值（空值默认0）
        NSString *key = [NSString stringWithFormat:@"%ld",modeValue];
        NSInteger dataValue = [data[key] integerValue];
        
        // 区分处理普通模式和Max+模式
        if (modeValue == 5) { // Max+ Mode (value=5)，特殊处理时间值转索引
            NSInteger maxIndex = 0;
            if (dataValue == 10) {
                maxIndex = 1;
            } else if (dataValue == 15) {
                maxIndex = 2;
            }
            modeDict[@"preSelectedIdx"] = @(maxIndex);
        } else if (modeValue >= 0 && modeValue <= 4) { // 普通清洁模式（0-4）
            // 直接将数值作为选中索引（0=ECO,1=NORMAL,2=DEEP）
            modeDict[@"preSelectedIdx"] = @(dataValue);
        }
    }
    
    // 重新添加modeCardView
    self.modeCardView = [[CRModeCardView alloc] initWithFrame:CGRectZero modeModels:tmodes selectIndex:selectIndex];
    self.modeCardView.delegate = self;
    
    [self.view addSubview:self.modeCardView];
    [self.modeCardView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.trailing.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        make.height.offset(Fit_Screen_W(180));
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate

#pragma -WPBluetoothUtilDelegate

- (void)wpBluetoothUtilDelegateWithConnectState:(CBManagerState)state
{
    _state = state;
    if (_state == CBManagerStatePoweredOff || _state == CBManagerStateUnauthorized) {
        [self.bluetoothBtn setImage:Image(@"bluetooth_disconnected") forState:UIControlStateNormal];
    }else{
        [self.bluetoothBtn setImage:Image(@"bluetooth_connected") forState:UIControlStateNormal];
    }
}

- (void)wpBluetoothUtilDelegateWithConnectDeviceSuccess:(BOOL)isSuccess
{
    if (isSuccess) {
        [self stopConnectTimer];
        [self.statesView configViewWithModel:self.model];
        [self.bluetoothBtn setImage:Image(@"bluetooth_connected") forState:UIControlStateNormal];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self getDeviceCleanPreData];
        });
    }else{
        [self.bluetoothBtn setImage:Image(@"bluetooth_disconnected") forState:UIControlStateNormal];
        [self reconnectBlurtooth];
        [self.statesView resetChargeValue];
    }
}

- (void)wpBluetoothUtilDelegateWithGetDeviceBaseInfoRes:(NSDictionary *)data
{
    NSDictionary *wifiRssi = data[@"wifi_rssi"];
    NSNumber *wifi_rssi_value = wifiRssi[@"value"];
    _wifiRssiValue = [wifi_rssi_value integerValue];
    if (_wifiRssiValue == 0 ) {
        [self.wifiBtn setImage:Image(@"wifi_disconnected") forState:UIControlStateNormal];
    }else{
        [self.wifiBtn setImage:Image(@"wifi_connected") forState:UIControlStateNormal];
    }
    
    [self.statesView configViewWithData:data];
    
    [[WPFMDBUtil sharedManager] deviceInfoToModelWithData:data deviceId:self.model.deviceId];
}

#pragma CRModeCardViewDelegate
///开始清洁
- (void)startModeDidSwitchToIndex:(NSInteger)index mode:(NSDictionary *)mode
{
    WPLog(@"选择的mode下标%ld",index);
}

///切换清洁强度
- (void)cleanModeDidChangeModeAtCardIndex:(NSInteger)index modeValue:(NSInteger)modeValue cleanModeValue:(NSInteger)cleanModeValue
{
    [WPCommandUtil switchModeWithDeviceId:self.model.deviceId mode: modeValue cleanMode:cleanModeValue result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令switch_mode的返回数据：%@",result);
        if ([result[@"code"] isEqual:@(0)]) {
            self.model.mode = modeValue;
            self.model.cleanMode = cleanModeValue;
            [self updateDB];
        }
    }];
}

#pragma mark - Event Response
///退出页面断开蓝牙
- (void)disconnectBluetooth
{
    [self.bluetoothUtil stopScan];
    [self stopConnectTimer];
    [WPCommandUtil disconnectBluetooth];
}
///点击告警
- (void)alarmClick
{

}
///点击更多
- (void)moreClick
{
    CRDeviceMoreVC *vc = [CRDeviceMoreVC new];
    vc.model = self.model;
    [self.navigationController pushViewController:vc animated:YES];
}

///点击蓝牙
- (void)blthClick
{
    if (_state == CBManagerStatePoweredOff || _state == CBManagerStateUnauthorized) {
        [MBProgressHUD showTips:[[WPLanguageUtil sharedManager] localizedStringForKey:@"bluetoothDisconnectedTip"]];
    }else if(_state == CBManagerStatePoweredOn && [self.bluetoothUtil getBluetoothIsConnectSuccess]){
        [MBProgressHUD showTips:[[WPLanguageUtil sharedManager] localizedStringForKey:@"bluetoothConnected"]];
    }else{
        [MBProgressHUD showTips:[[WPLanguageUtil sharedManager] localizedStringForKey:@"bluetoothPairing"]];
    }
}

///点击wifi
- (void)wifiClick
{
    if (_wifiRssiValue > 0) {
        [MBProgressHUD showTips:[[WPLanguageUtil sharedManager] localizedStringForKey:@"wifiConnected"]];
    }else{
        CRNetworkConfigurationVC *vc = [CRNetworkConfigurationVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

///点击设备基站
- (void)deviceClick
{
    
}


- (void)retrievalSetTap:(UITapGestureRecognizer*)sender
{
    CRRetrievalSetVC *vc = [CRRetrievalSetVC new];
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - Network Requests

- (void)getLatstData
{
    NSDictionary *params = @{
        @"isBeta": @"true"
    };
    [CRUserApiManager doGetLatestWithParameters:params result:^(NSDictionary * data, NSString * resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            NSInteger hardwareVersion = 0;
            NSInteger latestVersion = 0;
            if (WPStrIsNotEmpty(self.model.hardwareVersion)) {
                hardwareVersion = [self.model.hardwareVersion integerValue];
            }
            
            if (WPStrIsNotEmpty(data[@"VersionName"])) {
                latestVersion = [data[@"VersionName"] integerValue];
            }
            
            if (latestVersion > hardwareVersion) {
                [self showOTALatestData:data];
            }
           
        }
    }];
}

///获取设备清洁偏好
- (void)getDeviceCleanPreData
{
    [WPCommandUtil getDeviceCleanPreWithDeviceId:self.model.deviceId result:^(NSDictionary *result) {
        WPLog(@"收到了下发指令get_clean_pre的返回数据：%@",result);
        [self setModeViewWithData: result];
    }];
}

///获取当前地图数据
- (void)getMapData
{
    [WPCommandUtil getMapDataWithDeviceId: self.model.deviceId result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令get_map的返回数据：%@",result);
    }];
}


- (void)drawView
{
    // 模拟外围轮廓点（设备返回的原始坐标）
    NSArray *outlinePoints = @[
        [NSValue valueWithCGPoint:CGPointMake(109, 21)],
        [NSValue valueWithCGPoint:CGPointMake(315, 21)],
        [NSValue valueWithCGPoint:CGPointMake(315, 326)],
        [NSValue valueWithCGPoint:CGPointMake(109, 326)]
    ];
    // 绘制外围轮廓（自动适配视图大小）
    [self.dynamicDrawView drawOutlineWithPoints:outlinePoints mappingMode:WPCoordinateMappingModeFitView];
    
    // 模拟实时路径点
    NSArray *pathPoints = @[
        [NSValue valueWithCGPoint:CGPointMake(100, 100)],
        [NSValue valueWithCGPoint:CGPointMake(300, 200)],
        [NSValue valueWithCGPoint:CGPointMake(500, 150)],
        [NSValue valueWithCGPoint:CGPointMake(700, 400)]
    ];
    // 绘制实时路径（蓝色）
    [self.dynamicDrawView drawRealTimePathWithPoints:pathPoints color:[UIColor blueColor] mappingMode:WPCoordinateMappingModeFitView];
    
    // 模拟批量打点（1000个点，测试性能）
    NSMutableArray *batchPoints = [NSMutableArray array];
    NSMutableArray *batchColors = [NSMutableArray array];
    for (NSInteger i = 0; i < 1000; i++) {
        CGPoint randomPoint = CGPointMake(arc4random() % 1000, arc4random() % 800);
        [batchPoints addObject:[NSValue valueWithCGPoint:randomPoint]];
        
        // 随机颜色（红/绿/黄）
        NSArray *colors = @[[UIColor redColor], [UIColor greenColor], [UIColor yellowColor]];
        [batchColors addObject:colors[arc4random() % 3]];
    }
    // 批量绘制点（自动适配视图）
    [self.dynamicDrawView drawBatchPoints:batchPoints colors:batchColors mappingMode:WPCoordinateMappingModeFitView];
    
    // 绘制单个点（手动指定坐标映射）
    [self.dynamicDrawView setCustomMappingScale:0.8 offset:CGPointMake(50, 50)];
    [self.dynamicDrawView drawSinglePoint:CGPointMake(500, 400) color:[UIColor purpleColor] mappingMode:WPCoordinateMappingModeCustom];
}


///获取蓝牙管理器
- (void)initWPBluetoothUtil
{
    self.bluetoothUtil = [WPBluetoothUtil sharedUtil];
    self.bluetoothUtil.delegate = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.bluetoothUtil checkBluetoothWithService:WPCOMMUNICATION_SERVICE deviceSN:self.model.deviceSN];
    });
    
    [self startConnectTimer];
}


#pragma mark - Public Methods


#pragma mark - Private Methods

/// 重新连接蓝牙
- (void)reconnectBlurtooth
{
    [self.bluetoothUtil checkBluetoothWithService:WPCOMMUNICATION_SERVICE deviceSN:self.model.deviceSN];
    [self startConnectTimer];
}

/// 启动连接定时器（300秒）
- (void)startConnectTimer
{
    [self stopConnectTimer];
    _connetTimer = [NSTimer scheduledTimerWithTimeInterval:300.0
                                                      target:self
                                                    selector:@selector(disconnectBluetooth)
                                                    userInfo:nil
                                                     repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:_connetTimer forMode:NSRunLoopCommonModes];
}

/// 停止心跳定时器
- (void)stopConnectTimer
{
    if (_connetTimer) {
        [_connetTimer invalidate];
        _connetTimer = nil;
    }
}

///展示OTA最新升级版本信息
- (void)showOTALatestData:(NSDictionary*)data
{
    [CRNewVersionView showWithData:@{
        @"version": [NSString stringWithFormat:@"V%@",data[@"VersionName"]],
        @"content": data[@"Remark"],
        @"isMust": @(0),
    } update:^{
        WPLog(@"点击了更新----");
        [self sendOTAUpdateData:data];
    }];
}

///点击了OTA升级，发送升级信息
- (void)sendOTAUpdateData:(NSDictionary*)data
{
    [WPCommandUtil otaUpdateWithDeviceId:self.model.deviceId version:data[@"VersionName"] downLoadUrl:data[@"DownloadUrl"] md5Hash:data[@"Md5Hash"] result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到下发指令ota_upgrade的返回数据--->%@",result);
        if ([result[@"code"] isEqual:@(0) ]) {
            self.model.hardwareVersion = data[@"VersionName"];
            [self updateDB];
        }
    }];
}

///更新本地数据库
- (void)updateDB
{
    [[WPFMDBUtil sharedManager] manualUpdateDBDeviceData:self.model];
}

#pragma mark - Setters


#pragma mark - Getters
- (CRDeviceStatesView*)statesView
{
    if (!_statesView) {
        _statesView = [[CRDeviceStatesView alloc] initWithFrame:CGRectZero];
    }
    return _statesView;
}

- (CRNoMapView*)noMapView
{
    if (!_noMapView) {
        _noMapView = [[CRNoMapView alloc] initWithFrame:CGRectZero];
        [_noMapView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(retrievalSetTap:)]];
    }
    return _noMapView;
}

- (WPDynamicDrawView*)dynamicDrawView
{
    if (!_dynamicDrawView) {
        _dynamicDrawView = [[WPDynamicDrawView alloc] init];
    }
    return _dynamicDrawView;
}


- (NSArray*)modes
{
    if (!_modes) {
        _modes = @[
            @{
            @"title": @"Floor Mode",
            @"desc": @"Floor single clean mode",
            @"icon": @"floor_mode",
            @"value": @(1),
            @"bTitle": @"Preference",
            @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"NORMAL",@"icon":@"",@"value": @(1)},@{@"title":@"DEEP",@"icon":@"",@"value": @(2)}],
            @"preSelectedIdx": @(1),
            @"bDesc": @"Normal gear will take average cleaning time."
        },@{
            @"title": @"Wall Mode",
            @"desc": @"Wall single clean mode",
            @"icon": @"wall_mode",
            @"value": @(2),
            @"bTitle": @"Preference",
            @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"NORMAL",@"icon":@"",@"value": @(1)},@{@"title":@"DEEP",@"icon":@"",@"value": @(2)}],
            @"preSelectedIdx": @(1),
            @"bDesc": @"Normal gear will take average cleaning time."
        },@{
            @"title": @"Standard Mode",
            @"desc": @"Floor + Wall + Waterline \n multi-clean mode",
            @"icon": @"standard_mode",
            @"value": @(0),
            @"bTitle": @"Preference",
            @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"NORMAL",@"icon":@"",@"value": @(1)},@{@"title":@"DEEP",@"icon":@"",@"value": @(2)}],
            @"preSelectedIdx": @(1),
            @"bDesc": @"Normal gear will take average cleaning time."
        },@{
            @"title": @"Waterline Mode",
            @"desc": @"Waterline single clean mode",
            @"icon": @"waterline_mode",
            @"value": @(3),
            @"bTitle": @"Preference",
            @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"NORMAL",@"icon":@"",@"value": @(1)},@{@"title":@"DEEP",@"icon":@"",@"value": @(2)}],
            @"preSelectedIdx": @(1),
            @"bDesc": @"Normal gear will take average cleaning time."
        },@{
            @"title": @"Max+ Mode",
            @"desc": @"murky water clean mode",
            @"icon": @"max+_mode",
            @"value": @(5),
            @"bTitle": @"Round Time Set",
            @"preferences": @[@{@"title":@"5min",@"icon":@"",@"value": @(5)},@{@"title":@"10min",@"icon":@"",@"value": @(10)},@{@"title":@"15min",@"icon":@"",@"value": @(15)}],
            @"preSelectedIdx": @(0),
            @"bDesc": @""
        }
      ];
    }
    return _modes;
}

@end
