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
#import "CRNoDeviceView.h"
#import "CRDeviceModeView.h"

#import "WPSegmentedControl.h"
#import "WPDynamicDrawView.h"
#import "WPRippleView.h"

#import "CRModeScrollView.h"

#import "CRNewVersionView.h"

#import "CRDeviceItemModel.h"

#import "WPBluetoothUtil.h"
#import "WPMQTTClientUtil.h"

@interface CRDeviceInfoVC ()<CRModeScrollViewDelegate, CRModeChoseVCDelegate, WPBluetoothUtilDelegate>
{
    bool _isConnetSuccess;
}
@property(nonatomic, strong)CRDeviceStatesView *statesView;
@property(nonatomic, strong)CRNoDeviceView *noDeviceView;
@property(nonatomic, strong)CRDeviceModeView *modeView;
@property(nonatomic, strong)WPDynamicDrawView *dynamicDrawView;
@property(nonatomic, strong)WPBluetoothUtil *bluetoothUtil;
@property(nonatomic, strong)WPMQTTClientUtil *mqttUtil;

@property(nonatomic, strong)CRModeScrollView *modeScrollView;

@property(nonatomic, strong)NSArray *modes;

@end

@implementation CRDeviceInfoVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = self.model.DeviceName;
    self.isPopGestureEnabled = NO;
    _isConnetSuccess = NO;
    [self setNav];
    [self setSubView];
    [self initWPBluetoothUtil];
    [self initWPWebSocketUtil];
}

#pragma mark - Layout SubViews
- (void)setNav
{
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn addTarget:self action:@selector(backClick) forControlEvents:UIControlEventTouchUpInside];
    [backBtn setImage:Image(@"back") forState:UIControlStateNormal];
    [backBtn sizeToFit];
    UIBarButtonItem *backBar = [[UIBarButtonItem alloc] initWithCustomView:backBtn];
    
    self.navigationItem.leftBarButtonItem = backBar;
    
    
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
    
    //无设备view
    [contentView addSubview:self.noDeviceView];
    [self.noDeviceView mas_makeConstraints:^(MASConstraintMaker *make) {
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
//    [self.view addSubview:self.modeScrollView];
//    [self.modeScrollView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.leading.trailing.equalTo(self.view);
//        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
//        make.height.offset(140);
//    }];
    
    [self.view addSubview:self.modeView];
    [self.modeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.height.offset(80);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom).offset(-66);
    }];
    
    WPSegmentedControl *segmentedControl = [[WPSegmentedControl alloc] initWithFrame:CGRectZero radios:12.f selectedBgColor:Color_Theme_131F27 selectedColor:Color_White];
    segmentedControl.segmentTitles = @[@{@"title":@"Map",@"icon":@"map"}, @{@"title":@"Area",@"icon":@"area"}];
    [segmentedControl addTarget:self action:@selector(segmentValueChanged:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:segmentedControl];
    [segmentedControl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(56);
        make.left.right.equalTo(self.view).inset(20);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate

#pragma -WPBluetoothUtilDelegate

- (void)wpBluetoothUtilDelegateWithConnectDeviceSuccess:(BOOL)isSuccess
{
    _isConnetSuccess = isSuccess;
}

- (void)wpBluetoothUtilDelegateWithGetDeviceBaseInfoRes:(NSDictionary *)data
{
    [self.statesView configViewWithData:data];
}

//#pragma CRModeScrollViewDelegate
//
//- (void)cleanModeScrollView:(CRModeScrollView *)scrollView didSwitchToIndex:(NSInteger)index mode:(NSDictionary *)mode
//{
//    
//}
//- (void)cleanModeScrollView:(CRModeScrollView *)scrollView didChangeModeAtCardIndex:(NSInteger)index mode:(NSInteger)mode
//{
//    
//}

#pragma CRModeChoseVCDelegate
- (void)CRModeChoseVCDelegateSetMode:(NSDictionary *)mode
{
    WPLog(@"切换的模式数据%@",mode);
    [self.modeView configViewWithData:mode];
}

#pragma mark - Event Response

- (void)backClick
{
    [self.bluetoothUtil stopScan];
    if (_isConnetSuccess) {
        WPWeakSelf(self);
        [self.bluetoothUtil stopConnectDeviceWithRes:^(NSDictionary * _Nonnull result) {
            [weakself.navigationController popViewControllerAnimated:YES];
        }];
    }else{
        [self.navigationController popViewControllerAnimated:YES];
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


- (void)modeTap:(UITapGestureRecognizer*)sender
{
    CRModeChoseVC *vc = [CRModeChoseVC new];
    vc.delegate = self;
    [self.navigationController pushViewController: vc animated:YES];
}

- (void)segmentValueChanged:(WPSegmentedControl *)sender
{
    WPLog(@"选中了第 %ld 个分段", (long)sender.selectedSegmentIndex);
}

#pragma mark - Network Requests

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
    // 核心配置
    self.mqttUtil.clientId = @"AAAA0004";
    self.mqttUtil.host = @"124.71.207.93";
    self.mqttUtil.port = 9603;
    self.mqttUtil.webSocketPath = @"/mqtt";
    self.mqttUtil.deviceNo = @"10000052";
    self.mqttUtil.userNo = @"AAAA0004";
    self.mqttUtil.region = @"cn";
    
    // 回调
    self.mqttUtil.onStateChanged = ^(WPOCMQTTConnectState state) {
        WPLog(@"状态：%ld", state);
    };
    self.mqttUtil.onMessageReceived = ^(NSString *topic, NSString *message) {
        WPLog(@"收到消息：%@ -> %@", topic, message);
    };
    
    // 连接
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

- (CRNoDeviceView*)noDeviceView
{
    if (!_noDeviceView) {
        _noDeviceView = [[CRNoDeviceView alloc] initWithFrame:CGRectZero];
        [_noDeviceView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(retrievalSetTap:)]];
    }
    return _noDeviceView;
}

- (WPDynamicDrawView*)dynamicDrawView
{
    if (!_dynamicDrawView) {
        _dynamicDrawView = [[WPDynamicDrawView alloc] init];
    }
    return _dynamicDrawView;
}


- (CRDeviceModeView*)modeView
{
    if (!_modeView) {
        _modeView = [[CRDeviceModeView alloc] initWithFrame:CGRectZero];
        [_modeView addGestureRecognizer:[[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(modeTap:)]];
    }
    return _modeView;
}


- (NSArray*)modes
{
    if (!_modes) {
        _modes = @[
            @{
            @"title": @"Standard Mode",
            @"desc": @"Floor + Wall + Waterline \n multi-clean mode",
            @"icon": @"standard_mode",
            @"bTitle": @"Preference",
            @"preferences": @[@{@"title":@"ECO",@"icon":@""},@{@"title":@"Normal",@"icon":@""},@{@"title":@"Turbo",@"icon":@""}],
            @"bDesc": @"Normal gear will take average cleaning time."
        },@{
            @"title": @"Floor Mode",
            @"desc": @"Floor single clean mode",
            @"icon": @"floor_mode",
            @"bTitle": @"Preference",
            @"preferences": @[@{@"title":@"ECO",@"icon":@""},@{@"title":@"Normal",@"icon":@""},@{@"title":@"Turbo",@"icon":@""}],
            @"bDesc": @"Normal gear will take average cleaning time."
        },@{
            @"title": @"Wall Mode",
            @"desc": @"Wall single clean mode",
            @"icon": @"wall_mode",
            @"bTitle": @"Preference",
            @"preferences": @[@{@"title":@"ECO",@"icon":@""},@{@"title":@"Normal",@"icon":@""},@{@"title":@"Turbo",@"icon":@""}],
            @"bDesc": @"Normal gear will take average cleaning time."
        },@{
            @"title": @"Waterline Mode",
            @"desc": @"Waterline single clean mode",
            @"icon": @"waterline_mode",
            @"bTitle": @"Preference",
            @"preferences": @[@{@"title":@"ECO",@"icon":@""},@{@"title":@"Normal",@"icon":@""},@{@"title":@"Turbo",@"icon":@""}],
            @"bDesc": @"Normal gear will take average cleaning time."
        },@{
            @"title": @"Max+ Mode",
            @"desc": @"murky water clean mode",
            @"icon": @"max+_mode",
            @"bTitle": @"Round Time Set",
            @"preferences": @[@{@"title":@"5min",@"icon":@""},@{@"title":@"10min",@"icon":@""},@{@"title":@"15min",@"icon":@""}],
            @"bDesc": @""
        },@{
            @"title": @"Area Mode",
            @"desc": @"Floor area & edge clean mode",
            @"icon": @"area_mode",
            @"bTitle": @"",
            @"preferences": @[],
            @"bDesc": @""
        }];
    }
    return _modes;
}

- (CRModeScrollView*)modeScrollView
{
    if (!_modeScrollView) {
        _modeScrollView = [[CRModeScrollView alloc] initWithModeModels:self.modes];
        _modeScrollView.delegate = self;
    }
    return _modeScrollView;
}

@end
