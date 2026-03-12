//
//  CRDeviceInfoVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import "CRDeviceInfoVC.h"
#import "CRModeChoseVC.h"
#import "CRDeviceMoreVC.h"
#import "CRRetrievalSetVC.h"

#import "CRDeviceStatesView.h"
#import "CRCommonViews.h"
#import "CRNoMapView.h"
#import "CRModeCardView.h"

#import "WPDynamicDrawView.h"
#import "WPRippleView.h"

#import "CRNewVersionView.h"

#import "CRDeviceItemModel.h"
#import "WPBluetoothUtil.h"
#import "WPMQTTClientUtil.h"

@interface CRDeviceInfoVC ()<WPBluetoothUtilDelegate, CRModeCardViewDelegate>
{
    bool _isBluetoothConnetSuccess;
    bool _isMQTTConnetSuccess;
}
@property(nonatomic, strong)CRDeviceStatesView *statesView;
@property(nonatomic, strong)CRNoMapView *noMapView;
@property(nonatomic, strong)WPDynamicDrawView *dynamicDrawView;
@property(nonatomic, strong)CRModeCardView *modeCardView;

@property(nonatomic, strong)WPBluetoothUtil *bluetoothUtil;
@property(nonatomic, strong)WPMQTTClientUtil *mqttUtil;

@property(nonatomic, strong)NSArray *modes;

@end

@implementation CRDeviceInfoVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = self.model.DeviceName;
    _isBluetoothConnetSuccess = NO;
    _isMQTTConnetSuccess = NO;
    [self setNav];
    [self setSubView];
    [self initWPBluetoothUtil];
    [self initWPWebSocketUtil];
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
    UIButton *blthBtn = [CRCommonViews createCircleBtnWithIcon:@"bluetooth" bgColor:Color_Theme_131F27_10 radius:24.f];
    UIButton *wifiBtn = [CRCommonViews createCircleBtnWithIcon:@"wifi" bgColor:Color_Theme_131F27_10 radius:24.f];
    UIButton *addBtn = [CRCommonViews createCircleBtnWithIcon:@"icon1" bgColor:Color_Theme_131F27_10 radius:24.f];
    [btnView addSubview:blthBtn];
    [btnView addSubview:wifiBtn];
    [btnView addSubview:addBtn];
    
    [addBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(btnView);
        make.width.height.offset(48);
        make.centerY.equalTo(btnView.mas_centerY);
    }];
    
    [wifiBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(addBtn.mas_left).offset(-12);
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
    
     //滚动mode视图
    [self.view addSubview:self.modeCardView];
    [self.modeCardView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.trailing.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom).offset(-20);
        make.height.offset(Fit_Screen_W(180));
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate

#pragma -WPBluetoothUtilDelegate

- (void)wpBluetoothUtilDelegateWithConnectDeviceSuccess:(BOOL)isSuccess
{
    _isBluetoothConnetSuccess = isSuccess;
    if (isSuccess) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self getMapData];
            [self getMapListData];
        });
        
    }
}

- (void)wpBluetoothUtilDelegateWithGetDeviceBaseInfoRes:(NSDictionary *)data
{
    [self.statesView configViewWithData:data];
}

#pragma CRModeCardViewDelegate
///开始清洁
- (void)startModeDidSwitchToIndex:(NSInteger)index mode:(NSDictionary *)mode
{
    WPLog(@"选择的mode下标%ld,\nmode数据%@",index, mode);
    if (_isBluetoothConnetSuccess) {
        NSDictionary *payload = @{
            @"start_cleaning":@{
                @"mode":mode[@"value"],
            }
        };
        [self.bluetoothUtil deviceStartCleaningWithData:payload res:^(NSDictionary * _Nonnull result) {
                    
        }];
    }
}

///切换清洁强度
- (void)cleanModeDidChangeModeAtCardIndex:(NSInteger)index mode:(NSDictionary *)mode cleanModeValue:(NSInteger)cleanModeValue
{
    if (_isBluetoothConnetSuccess) {
        NSDictionary *payload = @{
            @"switch_mode":@{
                @"mode":mode[@"value"],
                @"clean_pre": @(cleanModeValue)
            }
        };
        
        [self.bluetoothUtil deviceSwitchModeWithData:payload res:^(NSDictionary * _Nonnull result) {
                    
        }];
    }
    
    
    if (_isMQTTConnetSuccess) {
        NSDictionary *payload = @{
            @"method": @"action",
            @"id": [NSDate current13BitTimeStamp],
            @"params": @{
                @"siid": @(2),
                @"aiid": @(3),
                @"in": @[
                    @{
                        @"switch_mode": @{
                            @"mode": mode[@"value"],
                            @"clean_pre": @(cleanModeValue)
                        }
                    }
                ]
            }
        };
        
        NSError *error = nil;
            NSData *jsonData = [NSJSONSerialization dataWithJSONObject:payload
                                                               options:0
                                                                 error:&error];
        NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        [self.mqttUtil publishMessage:jsonString toTopic:[NSString stringWithFormat:@"/ctrl/%@/",self.model.BluetoothDid] qos:WPMQTTQoSLevelAtMostOnce];
    }
    
}

#pragma mark - Event Response
///退出页面断开蓝牙
- (void)disconnectBluetooth
{
    [self.bluetoothUtil stopScan];
    if (_isBluetoothConnetSuccess) {
        [self.bluetoothUtil stopConnectDeviceWithRes:^(NSDictionary * _Nonnull result) {}];
    }
}

- (void)alarmClick
{
    [CRNewVersionView showWithData:@{
        @"version": @"V1.0.0",
        @"content": @"important reminderimportant reminimportant reminderimportant reminder",
        @"isMust": @(0),
    }];
}

- (void)moreClick
{
    CRDeviceMoreVC *vc = [CRDeviceMoreVC new];
    vc.model = self.model;
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)retrievalSetTap:(UITapGestureRecognizer*)sender
{
    CRRetrievalSetVC *vc = [CRRetrievalSetVC new];
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - Network Requests

///获取地图列表数据
- (void)getMapListData
{
    [self.bluetoothUtil getMapListWithRes:^(NSDictionary * _Nonnull result) {
        WPLog(@"获取到地图列表数据%@",result);
    }];
}

///获取当前地图数据
- (void)getMapData
{
    [self.bluetoothUtil getMapWithRes:^(NSDictionary * _Nonnull result) {
        WPLog(@"获取到当前地图数据%@",result);
    }];
}


- (void)drawView
{
    
    // 2. 模拟外围轮廓点（设备返回的原始坐标）
    NSArray *outlinePoints = @[
        [NSValue valueWithCGPoint:CGPointMake(109, 21)],
        [NSValue valueWithCGPoint:CGPointMake(315, 21)],
        [NSValue valueWithCGPoint:CGPointMake(315, 326)],
        [NSValue valueWithCGPoint:CGPointMake(109, 326)]
    ];
    // 绘制外围轮廓（自动适配视图大小）
    [self.dynamicDrawView drawOutlineWithPoints:outlinePoints mappingMode:WPCoordinateMappingModeFitView];
    
    // 3. 模拟实时路径点
    NSArray *pathPoints = @[
        [NSValue valueWithCGPoint:CGPointMake(100, 100)],
        [NSValue valueWithCGPoint:CGPointMake(300, 200)],
        [NSValue valueWithCGPoint:CGPointMake(500, 150)],
        [NSValue valueWithCGPoint:CGPointMake(700, 400)]
    ];
    // 绘制实时路径（蓝色）
    [self.dynamicDrawView drawRealTimePathWithPoints:pathPoints color:[UIColor blueColor] mappingMode:WPCoordinateMappingModeFitView];
    
    // 4. 模拟批量打点（1000个点，测试性能）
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
    
    // 5. 绘制单个点（手动指定坐标映射）
    [self.dynamicDrawView setCustomMappingScale:0.8 offset:CGPointMake(50, 50)];
    [self.dynamicDrawView drawSinglePoint:CGPointMake(500, 400) color:[UIColor purpleColor] mappingMode:WPCoordinateMappingModeCustom];
}


///获取蓝牙管理器
- (void)initWPBluetoothUtil
{
    self.bluetoothUtil = [WPBluetoothUtil sharedUtil];
    self.bluetoothUtil.delegate = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.bluetoothUtil checkBluetoothWithService:WPCOMMUNICATION_SERVICE deviceSN:self.model.BluetoothSN];
    });
}

- (void)initWPWebSocketUtil
{
    self.mqttUtil = [WPMQTTClientUtil sharedClient];
    self.mqttUtil.deviceNo = self.model.BluetoothDid;
    
    self.mqttUtil.onStateChanged = ^(WPOCMQTTConnectState state) {
        self->_isMQTTConnetSuccess = state == WPOCMQTTConnected;
    };
    [self.mqttUtil connect];
}


#pragma mark - Public Methods


#pragma mark - Private Methods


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


//- (CRDeviceModeView*)modeView
//{
//    if (!_modeView) {
//        _modeView = [[CRDeviceModeView alloc] initWithFrame:CGRectZero];
//        [_modeView addGestureRecognizer:[[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(modeTap:)]];
//    }
//    return _modeView;
//}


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

- (CRModeCardView*)modeCardView
{
    if (!_modeCardView) {
        _modeCardView = [[CRModeCardView alloc] initWithFrame:CGRectZero modeModels:self.modes];
        _modeCardView.delegate = self;
    }
    return _modeCardView;
}

@end
