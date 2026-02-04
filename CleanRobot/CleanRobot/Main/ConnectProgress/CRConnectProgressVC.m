//
//  CRConnectProgressVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/3.
//

#import "CRConnectProgressVC.h"
#import "CRConnectDeviceView.h"
#import "CRUserApiManager.h"
#import "WPBluetoothUtil.h"
@interface CRConnectProgressVC ()<WPBluetoothUtilDelegate,CRConnectDeviceViewDelegate>
@property(nonatomic, strong)WPBluetoothUtil *bluetoothUtil;
@property(nonatomic, strong)CRConnectDeviceView *connectDeviceView;
@end

@implementation CRConnectProgressVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = NSLocalizedString(@"connectToWifi", nil);
    self.isPopGestureEnabled = NO;
    [self setSubView];
    [self initWPBluetoothUtil];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    [self.view addSubview:self.connectDeviceView];
    
    [self.connectDeviceView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.left.right.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate

#pragma WPBluetoothUtilDelegate
- (void)wpBluetoothUtilDelegateWithConnectDeviceSuccess:(BOOL)isSuccess
{
    if (isSuccess) {
        [self.connectDeviceView configViewWithText:@"30%" desc:@"Connecting to network..." isConnectSuccess:NO isHiddenBtn:YES];
    }else{
        [self.connectDeviceView configViewWithText:NSLocalizedString(@"connectionFailed", nil) desc:@"" isConnectSuccess:NO isHiddenBtn:NO];
    }
}

- (void)wpBluetoothUtilDelegateWithSendHandDataSuccess:(BOOL)isSuccess did:(NSString *)did
{
    if (isSuccess) {
        [self sendHandSuccessDid:did];
    }else{
        [self.connectDeviceView configViewWithText:NSLocalizedString(@"connectionFailed", nil) desc:@"" isConnectSuccess:NO isHiddenBtn:NO];
    }
}


#pragma CRConnectDeviceViewDelegate
- (void)crConnectDeviceViewDelegateWithStartClick
{
    
}

- (void)crConnectDeviceViewDelegateWithTryAgainClick
{
    
}

#pragma mark - Event Response


#pragma mark - Network Requests
///获取蓝牙管理器
- (void)initWPBluetoothUtil
{
    self.bluetoothUtil = [WPBluetoothUtil sharedUtil];
    self.bluetoothUtil.delegate = self;
    [self connectDevice];
}

///连接设备
- (void)connectDevice
{
    [self.bluetoothUtil connectDeviceWithPeripheral:self.device[@"peripheral"]];
}

///握手成功后发送did到服务端
- (void)sendHandSuccessDid:(NSString*)did
{
    NSDictionary *params = @{
        @"BluetoothDid": did
    };
    [CRUserApiManager doGetQueryDeviceBindingStatusWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqual:@0]) {
            [self.connectDeviceView configViewWithText:@"60%" desc:@"Connecting to wifi..." isConnectSuccess:NO isHiddenBtn:YES];
        }else{
            [MBProgressHUD showTips:NSLocalizedString(@"bound", nil)];
            [self.connectDeviceView configViewWithText:NSLocalizedString(@"connectionFailed", nil) desc:@"" isConnectSuccess:NO isHiddenBtn:NO];
        }
    }];
}

///给设备配网
- (void)setDeviceWifi
{
    [self.bluetoothUtil setDeviceWifiWithPeripheral:self.device[@"peripheral"] wifiSSId:self.wifiSSID wifiPwd:self.wifiPwd];
}

#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (CRConnectDeviceView*)connectDeviceView
{
    if (!_connectDeviceView) {
        _connectDeviceView = [[CRConnectDeviceView alloc] initWithFrame:CGRectZero];
        [_connectDeviceView configViewWithText:@"0%" desc:@"Connecting to device..." isConnectSuccess:NO isHiddenBtn:YES];
        _connectDeviceView.delegate = self;
    }
    return _connectDeviceView;
}
@end
