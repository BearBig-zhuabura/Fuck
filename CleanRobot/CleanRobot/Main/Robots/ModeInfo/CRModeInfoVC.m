//
//  CRModeInfoVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/26.
//

#import "CRModeInfoVC.h"
#import "CRModeInfoItemCell.h"
#import "WPBluetoothUtil.h"
#import "WPMQTTClientUtil.h"
@interface CRModeInfoVC ()<UITableViewDelegate,UITableViewDataSource,CRModeInfoItemCellDelegate>
{
    NSInteger _modeValue;
    NSInteger _cleanModeValue;
}
@property (nonatomic, strong) UITableView* tableView;
@property (nonatomic, strong) NSMutableArray* mData;

@end

@implementation CRModeInfoVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"modeInfo"];
    _modeValue = 0;
    _cleanModeValue = 1;
    [self setSubView];
    [self getData];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIButton *saveBtn = [[UIButton alloc] init];
    saveBtn.layer.cornerRadius = 34.f;
    [saveBtn setBackgroundColor:Color_Theme_CFE9EF];
    [saveBtn setTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"save"] forState:UIControlStateNormal];
    [saveBtn setTitleColor:Color_Theme_131F27 forState:UIControlStateNormal];
    saveBtn.titleLabel.font = PoppinsFontRegular(20);
    [saveBtn addTarget:self action:@selector(saveClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:saveBtn];
    [saveBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.offset(68);
    }];
    
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.left.right.equalTo(self.view).inset(20);
        make.bottom.equalTo(saveBtn.mas_top).offset(-12);
    }];
}

#pragma mark - System Delegate
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return self.mData.count;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRModeInfoItemCell *cell = [CRModeInfoItemCell cellWithTableView:tableView];
    cell.delegate = self;
    NSDictionary *item = self.mData[indexPath.section];
    [cell configCellWithIndexPath:indexPath data:item selectedMode:_modeValue];
    return cell;
}


- (UIView*)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section
{
    return [UIView new];
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section
{
    return 12;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.section];
    NSNumber *value = item[@"value"];
    return _modeValue == [value integerValue] ? [CRModeInfoItemCell selectedCellHeight]: [CRModeInfoItemCell cellHeight];
}

#pragma mark - Custom Delegate
#pragma CRModeInfoItemCellDelegate
- (void)crModeInfoItemCellDelegateWithIndexPath:(NSIndexPath *)indexPath cleanModeIndex:(NSInteger)cleanModeIndex
{
    NSDictionary *item = self.mData[indexPath.section];
    NSNumber *value = item[@"value"];
    _modeValue = [value integerValue];
    NSArray *pres = item[@"preferences"];
    NSDictionary *preDict = pres[cleanModeIndex];
    NSNumber *pvalue = preDict[@"value"];
    _cleanModeValue = pvalue.integerValue;
    [self.tableView reloadData];
}

#pragma mark - Event Response
- (void)saveClick
{
    ///发送蓝牙指令
    if (self.isConnectBluetooth) {
        NSDictionary *payload = @{
            @"switch_mode":@{
                @"mode":@(_modeValue),
                @"clean_pre": @(_cleanModeValue)
            },
            @"id": [NSDate current13BitTimeStamp]
        };
        
        [[WPBluetoothUtil sharedUtil] deviceSwitchModeWithData:payload res:^(NSDictionary * _Nonnull result) {

        }];
    }else{
        ///发送MQTT指令
        if ([WPMQTTClientUtil sharedClient].isConnetSuccess) {
            NSDictionary *payload = @{
                @"method": @"action",
                @"id": [NSDate current13BitTimeStamp],
                @"params": @{
                    @"siid": @(2),
                    @"aiid": @(3),
                    @"in": @[
                        @{
                            @"switch_mode": @{
                                @"mode":@(_modeValue),
                                @"clean_pre": @(_cleanModeValue)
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

#pragma mark - Network Requests
- (void)getData
{
    [self.mData addObjectsFromArray:@[
        @{
        @"title": @"Standard Mode",
        @"value": @(0),
        @"desc": @"Floor + Wall + Waterline \n multi-clean mode",
        @"icon": @"standard_mode",
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"NORMAL",@"icon":@"",@"value": @(1)},@{@"title":@"DEEP",@"icon":@"",@"value": @(2)}],
        @"preSelectedIdx": @(1),
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Floor Mode",
        @"value": @(1),
        @"desc": @"Floor single clean mode",
        @"icon": @"floor_mode",
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"NORMAL",@"icon":@"",@"value": @(1)},@{@"title":@"DEEP",@"icon":@"",@"value": @(2)}],
        @"preSelectedIdx": @(1),
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Wall Mode",
        @"value": @(2),
        @"desc": @"Wall single clean mode",
        @"icon": @"wall_mode",
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"NORMAL",@"icon":@"",@"value": @(1)},@{@"title":@"DEEP",@"icon":@"",@"value": @(2)}],
        @"preSelectedIdx": @(1),
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Waterline Mode",
        @"value": @(3),
        @"desc": @"Waterline single clean mode",
        @"icon": @"waterline_mode",
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"NORMAL",@"icon":@"",@"value": @(1)},@{@"title":@"DEEP",@"icon":@"",@"value": @(2)}],
        @"preSelectedIdx": @(1),
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"TrueEdge Mode",
        @"value": @(4),
        @"desc": @"Edge single clean mode",
        @"icon": @"trueEdge_mode",
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"NORMAL",@"icon":@"",@"value": @(1)},@{@"title":@"DEEP",@"icon":@"",@"value": @(2)}],
        @"preSelectedIdx": @(1),
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Max+ Mode",
        @"value": @(5),
        @"desc": @"murky water clean mode",
        @"icon": @"max+_mode",
        @"bTitle": @"Round Time Set",
        @"preferences": @[@{@"title":@"5min",@"icon":@"",@"value": @(5)},@{@"title":@"10min",@"icon":@"",@"value": @(10)},@{@"title":@"15min",@"icon":@"",@"value": @(15)}],
        @"preSelectedIdx": @(1),
        @"bDesc": @""
    }
    ]];

    [self.tableView reloadData];
}

#pragma mark - Public Methods


#pragma mark - Private Methods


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
