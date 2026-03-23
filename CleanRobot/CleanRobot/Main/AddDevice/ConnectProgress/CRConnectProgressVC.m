//
//  CRConnectProgressVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/3.
//

#import "CRConnectProgressVC.h"
#import "CRConnectDeviceVC.h"
#import "CRConnectDeviceView.h"
#import "CRUserApiManager.h"
#import "WPBluetoothUtil.h"
@interface CRConnectProgressVC ()<WPBluetoothUtilDelegate,CRConnectDeviceViewDelegate>
{
    NSString *_deviceId;
}
@property(nonatomic, strong)WPBluetoothUtil *bluetoothUtil;
@property(nonatomic, strong)CRConnectDeviceView *connectDeviceView;
@end

@implementation CRConnectProgressVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectToWifi"];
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
        [self.connectDeviceView configViewWithText:@"30%" desc: [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectingToNetwork"] isConnectSuccess:YES isHiddenBtn:YES];
    }else{
        [self.connectDeviceView configViewWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"connectionFailed"] desc:[[WPLanguageUtil sharedManager] localizedStringForKey:@"connectionFailedDesc"] isConnectSuccess:NO isHiddenBtn:NO];
    }
}

- (void)wpBluetoothUtilDelegateWithSendHandDataSuccess:(BOOL)isSuccess did:(NSString *)did
{
    if (isSuccess) {
        _deviceId = did;
        [self sendHandSuccessWithDid:did];
    }else{
        [self.connectDeviceView configViewWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"connectionFailed"] desc:[[WPLanguageUtil sharedManager] localizedStringForKey:@"handshakeFailure"] isConnectSuccess:NO isHiddenBtn:NO];
    }
}

- (void)wpBluetoothUtilDelegateWithSendSetWifiDataSuccess:(BOOL)isSuccess
{
    if (isSuccess) {
        [self.connectDeviceView configViewWithText:@"90%" desc: [[WPLanguageUtil sharedManager] localizedStringForKey:@"bindDevice"] isConnectSuccess:YES isHiddenBtn:YES];
        [self bindDevice];
    }else{
        [self.connectDeviceView configViewWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"connectionFailed"] desc:[[WPLanguageUtil sharedManager] localizedStringForKey:@"connectingToWifiFail"] isConnectSuccess:NO isHiddenBtn:NO];
    }
}


#pragma CRConnectDeviceViewDelegate
- (void)crConnectDeviceViewDelegateWithStartClick
{
    [self.bluetoothUtil stopScan];
    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (void)crConnectDeviceViewDelegateWithTryAgainClick
{
    for (WPBaseViewController *vc in self.navigationController.viewControllers) {
        if ([vc isKindOfClass:[CRConnectDeviceVC class]]) {
            [self.navigationController popToViewController:vc animated:YES];
            break;
        }
    }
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
- (void)sendHandSuccessWithDid:(NSString*)did
{
    NSDictionary *params = @{
        @"BluetoothDid": did
    };
    [CRUserApiManager doGetQueryDeviceBindingStatusWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            [self.connectDeviceView configViewWithText:@"60%" desc: [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectingToWifi"] isConnectSuccess:YES isHiddenBtn:YES];
            [self setDeviceWifiWithDid:did];
        }else{
            [MBProgressHUD showTips: [[WPLanguageUtil sharedManager] localizedStringForKey:@"bound"]];
            [self.connectDeviceView configViewWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectionFailed"] desc:[[WPLanguageUtil sharedManager] localizedStringForKey:@"beenBond"] isConnectSuccess:NO isHiddenBtn:NO];
        }
    }];
}

///给设备配网
- (void)setDeviceWifiWithDid:(NSString*)did
{
    NSString *userCode = WPGetUserDefaults(WP_UserCode);
    [self.bluetoothUtil setDeviceWifiWithPeripheral:self.device[@"peripheral"] did:did wifiSSId:self.wifiSSID wifiPwd:self.wifiPwd uid:userCode];
}


///配网成功后绑定设备
- (void)bindDevice
{
    NSDictionary *params = @{
        @"BluetoothDid": _deviceId,
        @"MacAddress": self.device[@"macAddress"],
        @"DeviceName": self.device[@"deviceName"],
        @"DeviceType": @(0),
        @"BluetoothSN": self.device[@"deviceName"],
      };
    [CRUserApiManager doBindBluetoothDeviceWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            [self.connectDeviceView configViewWithText:@"100%" desc: [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectSuccess"] isConnectSuccess:YES isHiddenBtn:NO];
        }else{
            [self.connectDeviceView configViewWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectionFailed"] desc:[[WPLanguageUtil sharedManager] localizedStringForKey:@"bindFail"] isConnectSuccess:NO isHiddenBtn:NO];
        }
    }];
}


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (CRConnectDeviceView*)connectDeviceView
{
    if (!_connectDeviceView) {
        _connectDeviceView = [[CRConnectDeviceView alloc] initWithFrame:CGRectZero];
        [_connectDeviceView configViewWithText:@"0%" desc: [[WPLanguageUtil sharedManager] localizedStringForKey:@"connectingToDevice"] isConnectSuccess:YES isHiddenBtn:YES];
        _connectDeviceView.delegate = self;
    }
    return _connectDeviceView;
}
@end
