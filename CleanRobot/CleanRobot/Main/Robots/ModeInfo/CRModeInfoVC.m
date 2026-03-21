//
//  CRModeInfoVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/26.
//

#import "CRModeInfoVC.h"
#import "CRModeInfoItemCell.h"
#import "WPMQTTClientUtil.h"
#import "WPCommandUtil.h"
#import "CRDeviceModel.h"
@interface CRModeInfoVC ()<UITableViewDelegate,UITableViewDataSource,CRModeInfoItemCellDelegate>
{
    NSInteger _modeValue;
    NSInteger _cleanModeValue;
}
@property (nonatomic, strong) UITableView* tableView;
@property (nonatomic, strong) NSMutableArray* mData;
@property (nonatomic, strong) NSArray *modes;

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
    [self setModeWithData: @{
        @"4": @(1),
        @"1": @(1),
        @"6": @[@(0),@(1)],
        @"5": @(5),
        @"0": @(1),
        @"2": @(1),
        @"3": @(1),
    }];
    [self getDeviceCleanPreData];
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
    [WPCommandUtil switchModeWithDeviceId:self.model.deviceId mode:_modeValue cleanMode:_cleanModeValue result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令switch_mode的返回数据：%@",result);
        if ([result[@"code"] isEqual:@(0)]) {
            self.model.mode = self->_modeValue;
            self.model.cleanMode = self->_cleanModeValue;
            [self updateDB];
        }
    }];
}

#pragma mark - Network Requests
///获取设备清洁偏好
- (void)getDeviceCleanPreData
{
    [WPCommandUtil getDeviceCleanPreWithDeviceId:self.model.deviceId result:^(NSDictionary *result) {
        WPLog(@"收到了下发指令get_clean_pre的返回数据：%@",result);
        [self setModeWithData: result];
    }];
}

- (void)setModeWithData:(NSDictionary*)data
{
    NSMutableArray *tmodes = [NSMutableArray array];
    for (NSDictionary *modeDict in self.modes) {
        [tmodes addObject:[NSMutableDictionary dictionaryWithDictionary:modeDict]];
    }
    
    // 上一次设置的mode 和 cleanMode [0, 1]
    NSArray *lastPre = data[@"6"] ?: @[];
    
    // 默认选中
    NSInteger selectIndex = 0;
    if (lastPre.count > 1) {
        NSInteger lastModeValue = [lastPre[0] integerValue];
        for (NSInteger i = 0; i < tmodes.count; i++) {
            NSDictionary *modeDict = tmodes[i];
            NSInteger modeValue = [modeDict[@"value"] integerValue];
            if (modeValue == lastModeValue) {
                selectIndex = i;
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
        
        // Max+模式 是分钟
        if (modeValue == 5) {
            NSInteger maxIndex = 0;
            if (dataValue == 10) {
                maxIndex = 1;
            } else if (dataValue == 15) {
                maxIndex = 2;
            }
            modeDict[@"preSelectedIdx"] = @(maxIndex);
        } else if (modeValue >= 0 && modeValue <= 4) {
            // 直接将数值作为选中索引（0=ECO,1=NORMAL,2=DEEP）
            modeDict[@"preSelectedIdx"] = @(dataValue);
        }
    }
    
    [self.mData addObjectsFromArray: tmodes];
    [self.tableView reloadData];
}

#pragma mark - Public Methods


#pragma mark - Private Methods
///更新本地数据库
- (void)updateDB
{
    [[WPFMDBUtil sharedManager] manualUpdateDBDeviceData:self.model];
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

- (NSArray*)modes
{
    if (!_modes) {
        _modes = @[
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
        ];
    }
    return _modes;
}

@end
