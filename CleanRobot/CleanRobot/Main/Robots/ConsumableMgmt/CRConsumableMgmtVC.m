//
//  CRConsumableMgmtVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import "CRConsumableMgmtVC.h"
#import "CRConsumableMgmtItemCell.h"
#import "WPCommandUtil.h"
#import "CRDeviceModel.h"
#import "CRConsumablesModel.h"
@interface CRConsumableMgmtVC ()<UITableViewDelegate,UITableViewDataSource,CRConsumableMgmtItemCellDelegate>
{
    NSInteger _value;
}
@property (nonatomic, strong) UITableView* tableView;
@property (nonatomic, strong) NSMutableArray* mData;
@property (nonatomic, strong) NSArray *consumables;
@end

@implementation CRConsumableMgmtVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"consumableMgmt"];
    _value = -1;
    [self setSubView];
    [self getLocalData];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.left.right.equalTo(self.view).inset(20);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom).offset(-12);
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
    CRConsumableMgmtItemCell *cell = [CRConsumableMgmtItemCell cellWithTableView:tableView];
    NSDictionary *item = self.mData[indexPath.section];
    [cell configCellWithIndexPath:indexPath data:item selectValue:_value];
    cell.delegate = self;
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
    return value.integerValue == _value ? [CRConsumableMgmtItemCell selectedCellHeight]: [CRConsumableMgmtItemCell cellHeight];
}

#pragma mark - Custom Delegate
#pragma CRConsumableMgmtItemCellDelegate
- (void)crConsumableMgmtItemCellDelegateWithExpClick:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.section];
    NSNumber *value = item[@"value"];
    if (value.integerValue == _value) {
        _value = -1;
    }else{
        _value = value.integerValue;
    }
    [self.tableView reloadData];
}

- (void)crConsumableMgmtItemCellDelegateWithReplaceClick:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.section];
    [WPAlertView alertWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"replacedTips"] message:[NSString stringWithFormat:@"%@%@",[[WPLanguageUtil sharedManager] localizedStringForKey:@"replacedMessage"],[[WPLanguageUtil sharedManager] localizedStringForKey:item[@"title"]]] primaryButtonTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"confirm"] secondaryButtonTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"cancel"] primaryAction:^{
        
        if ([item[@"value"] isEqual:@(0)]) {
            [self replacedBrush];
        }else if([item[@"value"] isEqual:@(1)]){
            [self replacedFilter];
        }else if([item[@"value"] isEqual:@(2)]){
            [self replacedTread];
        }
        
    } secondaryAction:^{}];
}

#pragma mark - Event Response


#pragma mark - Network Requests
///获取本地数据
- (void)getLocalData
{
    WPFMDBUtil *db = [WPFMDBUtil sharedManager];
    NSArray *consumablesData = [db getAllConsumables];
    ///如果本地没有数据获取网络数据
    if (consumablesData.count == 0) {
        [self setDataWithData:@{
            @"0": @{
                @"last_time": [NSDate current10BitTimeStamp],
                @"component": @(100)
            },
            @"1": @{
                @"last_time": [NSDate current10BitTimeStamp],
                @"component": @(100)
            },
            @"2": @{
                @"last_time": [NSDate current10BitTimeStamp],
                @"component": @(100)
                }
            } isLocal:NO];
        
    }else{
        NSMutableDictionary *tempDict = [NSMutableDictionary dictionary];
        for (CRConsumablesModel *model in consumablesData) {
            [tempDict setObject:@{
                @"last_time": @(model.lastReplacementTime),
                @"component": @(model.component)
            } forKey: model.consumablesId];
        }
        
        [self setDataWithData: tempDict isLocal:YES];
    }
    
    
    ///1s 延时获取最新数据
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self getData];
    });
}

///获取耗材数据
- (void)getData
{
    [WPCommandUtil getWasteWithDeviceId:self.model.deviceId result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令get_waste的返回数据：%@",result);
        [self setDataWithData:result isLocal:NO];
    }];
}

///耗材数据格式化
- (void)setDataWithData:(NSDictionary*)data isLocal:(BOOL)isLocal
{
    NSMutableArray *tconsumables = [NSMutableArray arrayWithArray:self.consumables];
//    NSTimeInterval currentTimestamp = [[NSDate date] timeIntervalSince1970];
    for (NSInteger i = 0; i < tconsumables.count; i++) {
        NSDictionary *itemData = data[@(i).stringValue];
        if (!itemData) continue;
        NSTimeInterval timestamp = [itemData[@"last_time"] doubleValue];
        NSString *timeStr = [NSDate timeStampToString:timestamp format:@"yyyy-MM-dd HH:mm"];
        NSInteger component = [itemData[@"component"] integerValue];
        NSMutableDictionary *itemDict = [tconsumables[i] mutableCopy];
        itemDict[@"left"] = @(component);
        NSMutableArray *titems = [NSMutableArray array];
        NSArray *items = itemDict[@"items"];
        for (NSDictionary *subItem in items) {
            NSMutableDictionary *subItemDict = [subItem mutableCopy];
            if ([subItem[@"tag"] isEqual:@(1)]) {
                subItemDict[@"val"] = timeStr;
            }
            if ([subItem[@"tag"] isEqual:@(2)]) {
//                NSTimeInterval timeDiff = currentTimestamp - timestamp;
//                NSInteger hoursDiff = (NSInteger)(timeDiff / 3600);
                subItemDict[@"val"] = [NSString stringWithFormat:@"%@ %ld %@", [[WPLanguageUtil sharedManager] localizedStringForKey:@"remaining"],component,[[WPLanguageUtil sharedManager] localizedStringForKey:@"hours"]];
            }
            
            [titems addObject:subItemDict];
        }
        itemDict[@"items"] = titems;
        tconsumables[i] = itemDict;
    }
    [self.mData removeAllObjects];
    [self.mData addObjectsFromArray:tconsumables];
    [self.tableView reloadData];
    
    ///不是本地数据  更新到数据库
    if (!isLocal) {
        [self updateDB];
    }
}


- (void)replacedBrush
{
    [WPCommandUtil resetBrushWithDeviceId:self.model.deviceId result:^(NSDictionary *result) {
        WPLog(@"收到了下发指令reset_brush的返回数据：%@",result);
        [self handleResWithData:result];
    }];
}


- (void)replacedFilter
{
    [WPCommandUtil resetFilterWithDeviceId:self.model.deviceId result:^(NSDictionary *result) {
        WPLog(@"收到了下发指令reset_filter的返回数据：%@",result);
        [self handleResWithData:result];
    }];
}

- (void)replacedTread
{
    [WPCommandUtil resetTreadWithDeviceId:self.model.deviceId result:^(NSDictionary *result) {
        WPLog(@"收到了下发指令reset_Tread的返回数据：%@",result);
        [self handleResWithData:result];
    }];
}

#pragma mark - Public Methods


#pragma mark - Private Methods
///操作成功后获取数据  更新本地数据库
- (void)handleResWithData:(NSDictionary*)data
{
    if ([data[@"code"] isEqual:@(0)]) {
        [MBProgressHUD showTips:[[WPLanguageUtil sharedManager] localizedStringForKey:@"opSuccess"]];
        [self getData];
    }else{
        [MBProgressHUD showTips:[[WPLanguageUtil sharedManager] localizedStringForKey:@"opFail"]];
    }
}

///将数据存到数据库
- (void)updateDB
{
    for (NSDictionary *tempDict in self.mData) {
        CRConsumablesModel *model = [[CRConsumablesModel alloc] init];
        model.deviceId = self.model.deviceId;
        model.deviceSN = self.model.deviceSN;
        model.consumablesId = [NSString stringWithFormat:@"%@", tempDict[@"value"]];
        model.consumablesSN = [NSString stringWithFormat:@"%@", tempDict[@"value"]];
        model.consumablesName = [NSString stringWithFormat:@"%@", tempDict[@"title"]];
        model.consumablesType = @"";
        model.consumablesImage = tempDict[@"icon"];
        model.status = 0;
        model.updateTime = [NSDate currentTimes];
        NSNumber *left = tempDict[@"left"];
        model.component = [left integerValue];
        NSArray *items = tempDict[@"items"];
        if (items.count > 1) {
            NSDictionary *item1 = items[1];
            NSNumber *value = [NSDate dateStringTo10BitTimeStamp:item1[@"val"] format:@"yyyy-MM-dd HH:mm"];
            model.lastReplacementTime = [value integerValue];
        }
        
        [[WPFMDBUtil sharedManager] saveOrUpdateConsumables:model];
    }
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

- (NSArray*)consumables
{
    if (!_consumables) {
        _consumables = @[
            @{
            @"title": @"rollerBrush",
            @"icon": @"robot1",
            @"value": @(0),
            @"left": @(0),
            @"items":@[
                @{
                    @"title": @"consumableName",
                    @"val":@"rollerBrush",
                    @"tag": @(0),
                },
                @{
                    @"title": @"lastReplacementTime",
                    @"val":@"yyyy-MM-dd HH:mm",
                    @"tag": @(1),
                },
                @{
                    @"title": @"componentReplacement",
                    @"val":@"",
                    @"tag": @(2),
                },
            ],
        },@{
            @"title": @"replaceableUltraFineFilter",
            @"icon": @"robot1",
            @"value": @(1),
            @"left": @(0),
            @"items":@[
                @{
                    @"title": @"consumableName",
                    @"val":@"replaceableUltraFineFilter",
                    @"tag": @(0),
                },
                @{
                    @"title": @"lastReplacementTime",
                    @"val":@"yyyy-MM-dd HH:mm",
                    @"tag": @(1),
                },
                @{
                    @"title": @"componentReplacement",
                    @"val":@"",
                    @"tag": @(2),
                },
            ],
            
            },@{
                @"title": @"caterpillarTread",
                @"icon": @"robot1",
                @"value": @(2),
                @"left": @(0),
                @"items":@[
                    @{
                        @"title": @"consumableName",
                        @"val":@"caterpillarTread",
                        @"tag": @(0),
                    },
                    @{
                        @"title": @"lastReplacementTime",
                        @"val":@"yyyy-MM-dd HH:mm",
                        @"tag": @(1),
                    },
                    @{
                        @"title": @"componentReplacement",
                        @"val":@"",
                        @"tag": @(2),
                    },
                ],
                
                }
        ];
    }
    return _consumables;
}

@end
