//
//  CRConsumableMgmtVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import "CRConsumableMgmtVC.h"
#import "CRConsumableMgmtItemCell.h"
@interface CRConsumableMgmtVC ()<UITableViewDelegate,UITableViewDataSource,CRConsumableMgmtItemCellDelegate>
{
    NSString *_title;
}
@property (nonatomic, strong) UITableView* tableView;
@property (nonatomic, strong) NSMutableArray* mData;

@end

@implementation CRConsumableMgmtVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"consumableMgmt"];
    [self setSubView];
    [self getData];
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

#pragma mark - Event Response


#pragma mark - Network Requests
- (void)getData
{
    [self.mData addObjectsFromArray:@[
        @{
        @"title": @"Roller Brush",
        @"left": @"90",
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
                @"val":@"Remaining: 8760 hours"
            },
        ],
    },@{
        @"title": @"Replaceable Ultra-fine Filter",
        @"left": @"78",
        @"items":@[
            @{
                @"title": @"Consumable Name",
                @"val":@"Replaceable Ultra-fine Filter"
            },
            @{
                @"title": @"Last Replacement Time",
                @"val":@"yyyy-mm-dd hh:mm"
            },
            @{
                @"title": @"Component Replacement",
                @"val":@"Remaining: 8760 hours"
            },
        ],
        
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
