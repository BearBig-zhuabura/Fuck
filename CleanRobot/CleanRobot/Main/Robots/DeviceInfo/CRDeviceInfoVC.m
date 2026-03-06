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

@interface CRDeviceInfoVC ()<CRModeScrollViewDelegate, CRModeChoseVCDelegate>
@property(nonatomic, strong)CRDeviceStatesView *statesView;
@property(nonatomic, strong)CRNoDeviceView *noDeviceView;
@property(nonatomic, strong)CRDeviceModeView *modeView;
@property(nonatomic, strong)WPDynamicDrawView *dynamicDrawView;
@property(nonatomic, strong)WPBluetoothUtil *bluetoothUtil;

@property(nonatomic, strong)CRModeScrollView *modeScrollView;

@property(nonatomic, strong)NSArray *modes;

@end

@implementation CRDeviceInfoVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = self.model.DeviceName;
    [self setNav];
    [self setSubView];
    [self initWPBluetoothUtil];
    [self initWPWebSocketUtil];
}

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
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
    
    //无设备view
    [contentView addSubview:self.noDeviceView];
    [self.noDeviceView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(contentView).inset(20);
        make.top.equalTo(self.statesView.mas_bottom).offset(20);
        make.height.offset(400);
        make.bottom.equalTo(contentView).offset(-20);
    }];
    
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
#pragma CRModeScrollViewDelegate

- (void)cleanModeScrollView:(CRModeScrollView *)scrollView didSwitchToIndex:(NSInteger)index mode:(NSDictionary *)mode
{
    
}
- (void)cleanModeScrollView:(CRModeScrollView *)scrollView didChangeModeAtCardIndex:(NSInteger)index mode:(NSInteger)mode
{
    
}

#pragma CRModeChoseVCDelegate
- (void)CRModeChoseVCDelegateSetMode:(NSDictionary *)mode
{
    WPLog(@"切换的模式数据%@",mode);
    [self.modeView configViewWithData:mode];
}

#pragma mark - Event Response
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

///获取蓝牙管理器
- (void)initWPBluetoothUtil
{
    self.bluetoothUtil = [WPBluetoothUtil sharedUtil];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.bluetoothUtil checkBluetoothWithType:2 deviceSN:self.model.BluetoothSN];
    });
    
    WPWeakSelf(self);
    [[NSNotificationCenter defaultCenter] addObserverForName:kDeviceBaseInfoNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification * _Nonnull notification) {
        NSDictionary *userInfo = notification.userInfo;
        [weakself.statesView configViewWithData:userInfo];
    }];
}

- (void)initWPWebSocketUtil
{
    WPMQTTClientUtil *mqtt = [WPMQTTClientUtil sharedClient];
    // 核心配置
    mqtt.clientId = @"AAAA0004";
    mqtt.host = @"124.71.207.93";
    mqtt.port = 9603;
    mqtt.webSocketPath = @"/mqtt";
    mqtt.deviceNo = @"10000052";
    mqtt.userNo = @"AAAA0004";
    mqtt.region = @"cn";
    
    // 回调
    mqtt.onStateChanged = ^(WPOCMQTTConnectState state) {
        WPLog(@"状态：%ld", state);
    };
    mqtt.onMessageReceived = ^(NSString *topic, NSString *message) {
        WPLog(@"收到消息：%@ -> %@", topic, message);
    };
    
    // 连接
    [mqtt connect];
}


#pragma mark - Public Methods


#pragma mark - Private Methods
- (void)addLine
{
    // 随机生成起点和终点
    CGPoint start = CGPointMake(arc4random() % (NSInteger)(self.dynamicDrawView.bounds.size.width - 40) + 20,
                                arc4random() % (NSInteger)(self.dynamicDrawView.bounds.size.height - 40) + 20);
    CGPoint end = CGPointMake(arc4random() % (NSInteger)(self.dynamicDrawView.bounds.size.width - 40) + 20,
                              arc4random() % (NSInteger)(self.dynamicDrawView.bounds.size.height - 40) + 20);
    // 添加线（橙色，宽度2）
    [self.dynamicDrawView addLineFromPoint:start toPoint:end lineColor:[UIColor orangeColor] lineWidth:2.0];
}

- (void)addPoint
{
    CGPoint point = CGPointMake(arc4random() % (NSInteger)(self.dynamicDrawView.bounds.size.width - 20) + 10,
                                arc4random() % (NSInteger)(self.dynamicDrawView.bounds.size.height - 20) + 10);
    // 添加点（紫色，半径5）
    [self.dynamicDrawView addPointAt:point pointColor:[UIColor purpleColor] radius:5.0];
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

- (CRNoDeviceView*)noDeviceView
{
    if (!_noDeviceView) {
        _noDeviceView = [[CRNoDeviceView alloc] initWithFrame:CGRectZero];
        [_noDeviceView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(retrievalSetTap:)]];
    }
    return _noDeviceView;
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
