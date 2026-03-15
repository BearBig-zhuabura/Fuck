//
//  CRDeviceVersionVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/15.
//

#import "CRDeviceVersionVC.h"
#import "CRDeviceVersionItemCell.h"
#import "CRUserApiManager.h"
#import "CRDeviceVersionItemModel.h"
#import "WPBluetoothUtil.h"
#import "WPMQTTClientUtil.h"
@interface CRDeviceVersionVC ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic, strong) UITableView* tableView;
@property (nonatomic, strong) NSMutableArray* mData;

@end

@implementation CRDeviceVersionVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"otaUpdate"];
    [self setSubView];
    [self getData];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.left.right.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
}

#pragma mark - System Delegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.mData.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRDeviceVersionItemCell *cell = [CRDeviceVersionItemCell cellWithTableView:tableView];
    [cell configCellWithModel:self.mData[indexPath.row]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [self updateAlertWithModel:self.mData[indexPath.row]];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return [CRDeviceVersionItemCell cellHeight];
}
#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests
- (void)getData
{
    [CRUserApiManager doGetOTAVersionListResult:^(NSArray * _Nonnull data, NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"] && WPArrIsNotEmpty(data)) {
            NSArray *tempArr = [CRDeviceVersionItemModel mj_objectArrayWithKeyValuesArray:data];
            [self.mData removeAllObjects];
            [self.mData addObjectsFromArray:tempArr];
            [self.tableView reloadData];
        }
    }];
    
}

///发送OTA升级数据
- (void)sendOTADataWithModel:(CRDeviceVersionItemModel*)model
{
    if (self.isConnectBluetooth) {
        NSDictionary *payload = @{
            @"ota_upgrade": @{
                @"version": model.VersionName,
                @"download_url": model.DownloadUrl,
                @"md5_hash": model.Md5Hash,
                @"force_upgrade": @(false),
                @"user_confirm": @(true)
            },
            @"id": [NSDate current13BitTimeStamp],
        };
        [[WPBluetoothUtil sharedUtil] otaUpgradeWithData:payload res:^(NSDictionary * _Nonnull result) {
            WPLog(@"发送OTA升级数据--->%@",result);
        }];
    }else{
        ///发送MQTT指令
        if ([WPMQTTClientUtil sharedClient].isConnetSuccess) {
            NSDictionary *payload = @{
                @"method": @"action",
                @"id": [NSDate current13BitTimeStamp],
                @"params": @{
                    @"siid": @(1),
                    @"aiid": @(1),
                    @"in": @[
                        @{
                            @"ota_upgrade": @{
                                @"version": model.VersionName,
                                @"download_url": model.DownloadUrl,
                                @"md5_hash": model.Md5Hash,
                                @"force_upgrade": @(false)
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
            [[WPMQTTClientUtil sharedClient] publishMessage:jsonString toTopic:[NSString stringWithFormat:@"/ctrl/%@/",self.deviceId] qos:WPMQTTQoSLevelAtMostOnce];
        }
    }
    
}

#pragma mark - Public Methods


#pragma mark - Private Methods
- (void)updateAlertWithModel:(CRDeviceVersionItemModel*)model
{
    [WPAlertView alertWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"otaUpdateTips"] message:[NSString stringWithFormat:@"%@V%@",[[WPLanguageUtil sharedManager] localizedStringForKey:@"otaUpdateMessage"], model.VersionName] primaryButtonTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"cancel"] secondaryButtonTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"confirm"] primaryAction:^{
        
    } secondaryAction:^{
        [self sendOTADataWithModel:model];
    }];
}

#pragma mark - Setters


#pragma mark - Getters
- (UITableView*)tableView
{
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero];
        _tableView.backgroundColor = [UIColor clearColor];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.showsVerticalScrollIndicator = NO;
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

@end
