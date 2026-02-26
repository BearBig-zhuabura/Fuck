//
//  CRModeInfoVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/26.
//

#import "CRModeInfoVC.h"
#import "CRModeInfoItemCell.h"
@interface CRModeInfoVC ()<UITableViewDelegate,UITableViewDataSource,CRModeInfoItemCellDelegate>
{
    NSString *_modes;
}
@property (nonatomic, strong) UITableView* tableView;
@property (nonatomic, strong) NSMutableArray* mData;

@end

@implementation CRModeInfoVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = NSLocalizedString(@"modeInfo", nil);
    [self setSubView];
    [self getData];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIButton *saveBtn = [[UIButton alloc] init];
    saveBtn.layer.cornerRadius = 34.f;
    [saveBtn setBackgroundColor:Color_Theme_CFE9EF];
    [saveBtn setTitle:NSLocalizedString(@"save", nil) forState:UIControlStateNormal];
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
    [cell configCellWithIndexPath:indexPath data:item selectedMode:_modes];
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
    return [_modes isEqualToString: item[@"title"]] ? [CRModeInfoItemCell selectedCellHeight]: [CRModeInfoItemCell cellHeight];
}

#pragma mark - Custom Delegate
#pragma CRModeInfoItemCellDelegate
- (void)crModeInfoItemCellDelegateWithIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.section];
    _modes = item[@"title"];
    [self.tableView reloadData];
}

#pragma mark - Event Response
- (void)saveClick
{
    
}

#pragma mark - Network Requests
- (void)getData
{
    [self.mData addObjectsFromArray:@[
        @{
        @"title": @"Standard Mode",
        @"desc": @"Floor + Wall + Waterline \n multi-clean mode",
        @"icon": @"standard_mode",
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@""},@{@"title":@"Normal",@"icon":@""},@{@"title":@"Turbo",@"icon":@""}],
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Floor Mode",
        @"desc": @"Floor single clean mode",
        @"icon": @"floor_mode",
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@""},@{@"title":@"Normal",@"icon":@""},@{@"title":@"Turbo",@"icon":@""}],
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Wall Mode",
        @"desc": @"Wall single clean mode",
        @"icon": @"wall_mode",
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@""},@{@"title":@"Normal",@"icon":@""},@{@"title":@"Turbo",@"icon":@""}],
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Waterline Mode",
        @"desc": @"Waterline single clean mode",
        @"icon": @"waterline_mode",
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@""},@{@"title":@"Normal",@"icon":@""},@{@"title":@"Turbo",@"icon":@""}],
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"TrueEdge Mode",
        @"desc": @"Edge single clean mode",
        @"icon": @"trueEdge_mode",
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@""},@{@"title":@"Normal",@"icon":@""},@{@"title":@"Turbo",@"icon":@""}],
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Max+ Mode",
        @"desc": @"murky water clean mode",
        @"icon": @"max+_mode",
        @"bTitle": @"Round Time Set",
        @"preferences": @[@{@"title":@"5min",@"icon":@""},@{@"title":@"10min",@"icon":@""},@{@"title":@"15min",@"icon":@""}],
        @"bDesc": @""
    }
    ]];
    if (self.modes != nil && ![self.modes isEqualToString:@""]) {
        _modes = self.modes;
    }else{
        _modes = @"Standard Mode";
    }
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
//        LhkhWeakSelf(self);
//        _tableView.mj_header = [RefreshCatGifHeader headerWithRefreshingBlock:^{
//            [weakself getItemData];
//        }];
//
//        _tableView.mj_footer = [RefreshCatGifFooter footerWithRefreshingBlock:^{
//            [weakself loadMoreData];
//        }];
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
