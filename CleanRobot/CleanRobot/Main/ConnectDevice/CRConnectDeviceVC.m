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
@interface CRConnectDeviceVC ()<CRConnectTipViewDelegate,CRDoubleBtnViewDelegate,UITableViewDelegate,UITableViewDataSource, WPBluetoothUtilDelegate>
{
    NSString *_deviceId;
}

@property(nonatomic, strong)WPBluetoothUtil *bluetoothUtil;
@property(nonatomic, strong)CRConnectTipView *connectTipView;
@property(nonatomic, strong)CRSingleDeviceView *singleDeviceView;
@property(nonatomic, strong)UITableView* tableView;
@property(nonatomic, strong)NSMutableArray* mData;
@property(nonatomic, strong)CRDoubleBtnView *btnsView;
@property(nonatomic, strong)CRSearchDeviceView *searchView;
@end

@implementation CRConnectDeviceVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = NSLocalizedString(@"connectDevices", nil);
//    [self setNav];
    [self setSubView];
    [self initWPBluetoothUtil];
}


#pragma mark - Layout SubViews
- (void)setNav
{
    UIButton *scanBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [scanBtn addTarget:self action:@selector(scanClick) forControlEvents:UIControlEventTouchUpInside];
    [scanBtn setImage:Image(@"scan") forState:UIControlStateNormal];
    [scanBtn sizeToFit];
    UIBarButtonItem *scanBar = [[UIBarButtonItem alloc] initWithCustomView:scanBtn];

    UIBarButtonItem *space = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil];
    space.width = 16;

    UIButton *listBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [listBtn addTarget:self action:@selector(listClick) forControlEvents:UIControlEventTouchUpInside];
    [listBtn setImage:Image(@"list") forState:UIControlStateNormal];
    [listBtn sizeToFit];
    UIBarButtonItem *listBar = [[UIBarButtonItem alloc] initWithCustomView:listBtn];
    self.navigationItem.rightBarButtonItems = @[listBar,space,scanBar];
}

- (void)setSubView
{
    [self.view addSubview:self.connectTipView];
    [self.connectTipView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.bottom.equalTo(self.view);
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
        make.top.left.right.equalTo(self.view);
        make.bottom.equalTo(self.btnsView.mas_top).offset(-10);
    }];
    
    [self.view addSubview:self.searchView];
    [self.searchView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.equalTo(self.view);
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
    [cell configCellWithIndexPath:indexPath title:item[@"title"] selDeviceId:_deviceId ids:item[@"id"]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.row];
    _deviceId = item[@"id"];
    [self.tableView reloadData];
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return [CRDeviceItemCell cellHeight];
}

#pragma mark - Custom Delegate

#pragma WPBluetoothUtilDelegate
- (void)wpBluetoothUtilDelegateWithScanDeviceRes:(NSArray *)devices
{
    
}


#pragma CRConnectTipViewDelegate
- (void)crConnectTipViewDelegateWithStep:(NSInteger)step
{
    if (step == 2) {
        self.connectTipView.hidden = YES;
        self.tableView.hidden = YES;
        self.searchView.hidden = YES;
        self.singleDeviceView.hidden = NO;
        self.btnsView.hidden = NO;
    }
}

#pragma CRDoubleBtnViewDelegate
- (void)crDoubleBtnViewDelegateClick:(NSInteger)tag
{
    if (tag == 1) {
        self.connectTipView.hidden = YES;
        self.tableView.hidden = YES;
        self.singleDeviceView.hidden = YES;
        self.btnsView.hidden = YES;
        self.searchView.hidden = NO;
//        [self.navigationController pushViewController:[CRNetworkConfigVC new] animated:YES];
    }
    
}

#pragma mark - Event Response
- (void)scanClick
{
    self.connectTipView.hidden = YES;
    self.searchView.hidden = YES;
    self.tableView.hidden = YES;
    self.singleDeviceView.hidden = NO;
    self.btnsView.hidden = NO;
}

- (void)listClick
{
    self.connectTipView.hidden = YES;
    self.singleDeviceView.hidden = YES;
    self.searchView.hidden = YES;
    self.tableView.hidden = NO;
    self.btnsView.hidden = NO;
    [self getData];
}

#pragma mark - Network Requests
- (void)getData
{
    [self.mData addObjectsFromArray:@[
        @{
        @"title": @"BluetaniX HydriX 2S",
        @"id": @"1"
    },@{
        @"title": @"BluetaniX HydriX 2S1",
        @"id": @"2"
    },@{
        @"title": @"BluetaniX HydriX 2S3",
        @"id": @"3"
    }
    ]];
    
    [self.tableView reloadData];
}

///初始化蓝牙管理器
- (void)initWPBluetoothUtil
{
    self.bluetoothUtil = [WPBluetoothUtil sharedUtil];
    self.bluetoothUtil.delegate = self;
    [self.bluetoothUtil checkBluetoothWithType:1];
}


#pragma mark - Public Methods


#pragma mark - Private Methods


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

- (CRSearchDeviceView*)searchView
{
    if (!_searchView) {
        _searchView = [[CRSearchDeviceView alloc] initWithFrame:CGRectZero];
        _searchView.hidden = YES;
    }
    return _searchView;
}

@end
