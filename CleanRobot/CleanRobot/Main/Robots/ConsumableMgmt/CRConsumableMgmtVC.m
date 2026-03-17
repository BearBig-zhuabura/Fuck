//
//  CRConsumableMgmtVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import "CRConsumableMgmtVC.h"
#import "CRConsumableMgmtItemCell.h"
#import "WPCommandUtil.h"
@interface CRConsumableMgmtVC ()<UITableViewDelegate,UITableViewDataSource,CRConsumableMgmtItemCellDelegate>
{
    NSString *_title;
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
    [self setSubView];
    [self getData];
    [self setDataWithData:@{
        @"0": @{
            @"last_time": [NSDate current10BitTimeStamp],
            @"component": @(0)
        },
        @"1": @{
            @"last_time": [NSDate current10BitTimeStamp],
            @"component": @(0)
        },
        @"2": @{
            @"last_time": [NSDate current10BitTimeStamp],
            @"component": @(0)
            }
        }];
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
    [cell configCellWithIndexPath:indexPath data:item selectTitle:_title];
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
    return [item[@"title"] isEqualToString:_title] ? [CRConsumableMgmtItemCell selectedCellHeight]: [CRConsumableMgmtItemCell cellHeight];
}

#pragma mark - Custom Delegate
#pragma CRConsumableMgmtItemCellDelegate
- (void)crConsumableMgmtItemCellDelegateWithExpClick:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.section];
    if ([item[@"title"] isEqualToString:_title]) {
        _title = @"";
    }else{
        _title = item[@"title"];
    }
    [self.tableView reloadSections:[[NSIndexSet alloc]initWithIndex:indexPath.section] withRowAnimation:UITableViewRowAnimationAutomatic];
}

- (void)crConsumableMgmtItemCellDelegateWithReplaceClick:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.section];
    [WPAlertView alertWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"replacedTips"] message:[[WPLanguageUtil sharedManager] localizedStringForKey:@"replacedMessage"] primaryButtonTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"confirm"] secondaryButtonTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"cancel"] primaryAction:^{
        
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
///获取耗材数据
- (void)getData
{
    [WPCommandUtil getWasteWithDeviceId:self.deviceId result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令get_waste的返回数据：%@",result);
        [self setDataWithData:result];
    }];
}

///耗材数据格式化
- (void)setDataWithData:(NSDictionary*)data
{
    NSMutableArray *tconsumables = [NSMutableArray arrayWithArray:self.consumables];
    NSTimeInterval currentTimestamp = [[NSDate date] timeIntervalSince1970];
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
            if ([subItem[@"title"] isEqualToString:@"Last Replacement Time"]) {
                subItemDict[@"val"] = timeStr;
            }
            if ([subItem[@"title"] isEqualToString:@"Component Replacement"]) {
                NSTimeInterval timeDiff = currentTimestamp - timestamp;
                NSInteger hoursDiff = (NSInteger)(timeDiff / 3600);
                subItemDict[@"val"] = [NSString stringWithFormat:@"Remaining: %ld hours", (long)hoursDiff];
            }
            
            [titems addObject:subItemDict];
        }
        itemDict[@"items"] = titems;
        tconsumables[i] = itemDict;
    }
    
    [self.mData addObjectsFromArray:tconsumables];
    [self.tableView reloadData];
}


- (void)replacedBrush
{
    [WPCommandUtil resetBrushWithDeviceId:self.deviceId result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令reset_brush的返回数据：%@",result);
    }];
}


- (void)replacedFilter
{
    [WPCommandUtil resetFilterWithDeviceId:self.deviceId result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令reset_filter的返回数据：%@",result);
    }];
}

- (void)replacedTread
{
    [WPCommandUtil resetTreadWithDeviceId:self.deviceId result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令reset_Tread的返回数据：%@",result);
    }];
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

- (NSArray*)consumables
{
    if (!_consumables) {
        _consumables = @[
            @{
            @"title": @"Roller Brush",
            @"value": @(0),
            @"left": @(0),
            @"items":@[
                @{
                    @"title": @"Consumable Name",
                    @"val":@"Roller Brush"
                },
                @{
                    @"title": @"Last Replacement Time",
                    @"val":@"yyyy-mm-dd hh:mm"
                },
                @{
                    @"title": @"Component Replacement",
                    @"val":@"Remaining: 0 hours"
                },
            ],
        },@{
            @"title": @"Replaceable Ultra-fine Filter",
            @"value": @(1),
            @"left": @(0),
            @"items":@[
                @{
                    @"title": @"Consumable Name",
                    @"val":@"Ultra-fine Filter"
                },
                @{
                    @"title": @"Last Replacement Time",
                    @"val":@"yyyy-mm-dd hh:mm"
                },
                @{
                    @"title": @"Component Replacement",
                    @"val":@"Remaining: 0 hours"
                },
            ],
            
            },@{
                @"title": @"Caterpillar Tread",
                @"value": @(2),
                @"left": @(0),
                @"items":@[
                    @{
                        @"title": @"Consumable Name",
                        @"val":@"Tread"
                    },
                    @{
                        @"title": @"Last Replacement Time",
                        @"val":@"yyyy-mm-dd hh:mm"
                    },
                    @{
                        @"title": @"Component Replacement",
                        @"val":@"Remaining: 0 hours"
                    },
                ],
                
                }
        ];
    }
    return _consumables;
}

@end
