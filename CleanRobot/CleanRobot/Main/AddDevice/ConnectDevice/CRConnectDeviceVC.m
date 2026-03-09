//
//  CRConnectDeviceVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/17.
//

#import "CRConnectDeviceVC.h"
#import "CRNetworkConfigVC.h"
#import "CRConnectTipView.h"
#import "CRSingleDeviceView.h"
#import "CRSearchDeviceView.h"
#import "CRDeviceItemCell.h"
#import "CRDoubleBtnView.h"

#import "WPBluetoothUtil.h"
#import "WPWifiUtil.h"


@interface CRConnectDeviceVC ()<CRConnectTipViewDelegate,CRSearchDeviceViewDelegate,CRDoubleBtnViewDelegate,UITableViewDelegate,UITableViewDataSource, WPBluetoothUtilDelegate>
{
    NSString *_selectDeviceName;
    NSDictionary *_selectDevice;
    
    NSTimer *_countdownTimer;
    NSInteger _countdownSeconds;
}
@property(nonatomic, strong)WPBluetoothUtil *bluetoothUtil;
@property(nonatomic, strong)CRConnectTipView *connectTipView; //打开设备蓝牙提示
@property(nonatomic, strong)CRSearchDeviceView *searchView; //扫描设备
@property(nonatomic, strong)CRSingleDeviceView *singleDeviceView; //单设备页面显示
@property(nonatomic, strong)UITableView* tableView; //多设备时页面显示
@property(nonatomic, strong)NSMutableArray* mData;
@property(nonatomic, strong)CRDoubleBtnView *btnsView; //连接按钮

@end

@implementation CRConnectDeviceVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectDevices"];
//    [self setNav];
    [self setSubView];
    [self initWPBluetoothUtil];
}

- (void)dealloc
{
    [_countdownTimer invalidate];
    _countdownTimer = nil;
}


#pragma mark - Layout SubViews
//- (void)setNav
//{
//    UIButton *scanBtn = [UIButton buttonWithType:UIButtonTypeCustom];
//    [scanBtn addTarget:self action:@selector(scanClick) forControlEvents:UIControlEventTouchUpInside];
//    [scanBtn setImage:Image(@"scan") forState:UIControlStateNormal];
//    [scanBtn sizeToFit];
//    UIBarButtonItem *scanBar = [[UIBarButtonItem alloc] initWithCustomView:scanBtn];
//
//    UIBarButtonItem *space = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil];
//    space.width = 16;
//
//    UIButton *listBtn = [UIButton buttonWithType:UIButtonTypeCustom];
//    [listBtn addTarget:self action:@selector(listClick) forControlEvents:UIControlEventTouchUpInside];
//    [listBtn setImage:Image(@"list") forState:UIControlStateNormal];
//    [listBtn sizeToFit];
//    UIBarButtonItem *listBar = [[UIBarButtonItem alloc] initWithCustomView:listBtn];
//    self.navigationItem.rightBarButtonItems = @[listBar,space,scanBar];
//}

- (void)setSubView
{
    [self.view addSubview:self.connectTipView];
    [self.connectTipView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.left.right.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
    
    [self.view addSubview:self.singleDeviceView];
    [self.singleDeviceView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(246);
        make.height.offset(285);
        make.centerX.equalTo(self.view.mas_centerX);
        make.centerY.equalTo(self.view.mas_centerY);
    }];
    
    [self.view addSubview:self.btnsView];
    [self.btnsView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.height.offset(68);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
    
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.left.right.equalTo(self.view);
        make.bottom.equalTo(self.btnsView.mas_top).offset(-10);
    }];
    
    [self.view addSubview:self.searchView];
    [self.searchView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.left.right.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
}

#pragma mark - System Delegate
#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.mData.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRDeviceItemCell *cell = [CRDeviceItemCell cellWithTableView:tableView];
    NSDictionary *item = self.mData[indexPath.row];
    [cell configCellWithIndexPath:indexPath title:item[@"deviceName"] selDeviceName:_selectDeviceName];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.row];
    _selectDeviceName = item[@"deviceName"];
    _selectDevice = item;
    [self.tableView reloadData];
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return [CRDeviceItemCell cellHeight];
}

#pragma mark - Custom Delegate

#pragma WPBluetoothUtilDelegate
- (void)wpBluetoothUtilDelegateWithScanDevices:(NSArray *)devices
{
    if (devices.count > 0) {
        self.connectTipView.hidden = YES;
        self.searchView.hidden = YES;
        self.btnsView.hidden = NO;
        [self.mData removeAllObjects];
        [self.mData addObjectsFromArray:devices];
        if (self.mData.count == 1) {
            self.tableView.hidden = YES;
            self.singleDeviceView.hidden = NO;
            _selectDevice = self.mData.firstObject;
            [self.singleDeviceView configViewWithText:_selectDevice[@"deviceName"]];
        }else{
            self.tableView.hidden = NO;
            self.singleDeviceView.hidden = YES;
            [self.tableView reloadData];
        }
    }else{
        self.connectTipView.hidden = YES;
        self.tableView.hidden = YES;
        self.searchView.hidden = NO;
        self.singleDeviceView.hidden = YES;
        self.btnsView.hidden = YES;
        [self.searchView configViewWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectionFailed"] desc: [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectionFailedDesc"] isHiddenBtn:NO];
    }
    
    [_countdownTimer invalidate];
    _countdownTimer = nil;
    [self.bluetoothUtil stopScan];
}


#pragma CRConnectTipViewDelegate
- (void)crConnectTipViewDelegateWithStep:(NSInteger)step
{
    if (step == 2) {
        self.connectTipView.hidden = YES;
        [self.connectTipView configViewWithStep:1];
        self.tableView.hidden = YES;
        self.searchView.hidden = NO;
        [self.searchView configViewWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:@"searching"] desc: [[WPLanguageUtil sharedManager] localizedStringForKey:@"searchingDesc"] isHiddenBtn:YES];
        self.singleDeviceView.hidden = YES;
        self.btnsView.hidden = YES;
        [self.mData removeAllObjects];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.bluetoothUtil checkBluetoothWithService:WPNETWORK_SERVICE deviceSN:@""];
        });
        
        _countdownSeconds = 120;
        [self startCountdown];
    }
}

#pragma CRSearchDeviceViewDelegate
- (void)crSearchDeviceViewDelegateWithTryAgainClick
{
    self.connectTipView.hidden = NO;
    self.tableView.hidden = YES;
    self.searchView.hidden = YES;
    self.singleDeviceView.hidden = YES;
    self.btnsView.hidden = YES;
}

#pragma CRDoubleBtnViewDelegate
- (void)crDoubleBtnViewDelegateClick:(NSInteger)tag
{
    if (tag == 1) {
        CRNetworkConfigVC *vc = [CRNetworkConfigVC new];
        vc.device = _selectDevice;
        [self.navigationController pushViewController:vc animated:YES];
    }else{
        self.connectTipView.hidden = YES;
        self.tableView.hidden = YES;
        self.searchView.hidden = NO;
        [self.searchView configViewWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:@"searching"] desc: [[WPLanguageUtil sharedManager] localizedStringForKey:@"searchingDesc"] isHiddenBtn:YES];
        self.singleDeviceView.hidden = YES;
        self.btnsView.hidden = YES;
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.bluetoothUtil checkBluetoothWithService:WPNETWORK_SERVICE deviceSN:@""];
        });
        
        _countdownSeconds = 120;
        [self startCountdown];
    }
    
}

#pragma mark - Event Response
//- (void)scanClick
//{
//    self.connectTipView.hidden = YES;
//    self.searchView.hidden = YES;
//    self.tableView.hidden = YES;
//    self.singleDeviceView.hidden = NO;
//    self.btnsView.hidden = NO;
//}
//
//- (void)listClick
//{
//    self.connectTipView.hidden = YES;
//    self.singleDeviceView.hidden = YES;
//    self.searchView.hidden = YES;
//    self.tableView.hidden = NO;
//    self.btnsView.hidden = NO;
//    [self getData];
//}

#pragma mark - Network Requests
- (void)getData
{
    [self.mData removeAllObjects];
    [self.tableView reloadData];
}

///初始化蓝牙管理器
- (void)initWPBluetoothUtil
{
    self.bluetoothUtil = [WPBluetoothUtil sharedUtil];
    self.bluetoothUtil.delegate = self;
}


#pragma mark - Public Methods
- (void)reSearchDevice
{
    self.connectTipView.hidden = YES;
    self.tableView.hidden = YES;
    self.searchView.hidden = NO;
    [self.searchView configViewWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:@"searching"] desc:[[WPLanguageUtil sharedManager] localizedStringForKey:@"searchingDesc"] isHiddenBtn:YES];
    self.singleDeviceView.hidden = YES;
    self.btnsView.hidden = YES;
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.bluetoothUtil checkBluetoothWithService:WPNETWORK_SERVICE deviceSN:@""];
    });
    
    _countdownSeconds = 120;
    [self startCountdown];
}

#pragma mark - Private Methods
//扫描倒计时逻辑
- (void)startCountdown
{
    // 先销毁旧定时器
    if (_countdownTimer != nil) {
        [_countdownTimer invalidate];
    }
    _countdownTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateCountdown) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:_countdownTimer forMode:NSRunLoopCommonModes];
}

- (void)updateCountdown
{
    _countdownSeconds--;
    if (_countdownSeconds <= 0) {
        
        self.connectTipView.hidden = YES;
        self.tableView.hidden = YES;
        self.searchView.hidden = NO;
        self.singleDeviceView.hidden = YES;
        self.btnsView.hidden = YES;
        [self.searchView configViewWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectionFailed"] desc: [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectionFailedDesc"] isHiddenBtn:NO];
        
        [self.bluetoothUtil stopScan];
        
        [_countdownTimer invalidate];
        _countdownTimer = nil;
    }
}

#pragma mark - Setters


#pragma mark - Getters
- (CRConnectTipView*)connectTipView
{
    if (!_connectTipView) {
        _connectTipView = [[CRConnectTipView alloc] initWithFrame:CGRectZero];
        _connectTipView.delegate = self;
    }
    return _connectTipView;
}

- (CRSearchDeviceView*)searchView
{
    if (!_searchView) {
        _searchView = [[CRSearchDeviceView alloc] initWithFrame:CGRectZero];
        _searchView.delegate = self;
        _searchView.hidden = YES;
    }
    return _searchView;
}

- (CRSingleDeviceView*)singleDeviceView
{
    if (!_singleDeviceView) {
        _singleDeviceView = [[CRSingleDeviceView alloc] initWithFrame:CGRectZero];
        _singleDeviceView.hidden = YES;
    }
    return _singleDeviceView;
}

- (UITableView*)tableView
{
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero];
        _tableView.backgroundColor = [UIColor clearColor];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.hidden = YES;
    }
    return _tableView;
}

- (NSMutableArray*)mData
{
    if (!_mData) {
        _mData = [NSMutableArray array];
    }
    return _mData;
}

- (CRDoubleBtnView*)btnsView
{
    if (!_btnsView) {
        _btnsView = [[CRDoubleBtnView alloc] initWithFrame:CGRectZero];
        _btnsView.delegate = self;
        _btnsView.hidden = YES;
    }
    return _btnsView;
}



@end
