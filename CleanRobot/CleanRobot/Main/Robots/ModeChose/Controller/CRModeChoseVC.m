//
//  CRModeChoseVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import "CRModeChoseVC.h"
#import "CRModeItemCell.h"
#import "WPBluetoothUtil.h"
@interface CRModeChoseVC ()<UITableViewDelegate,UITableViewDataSource,CRModeItemCellDelegate>
{
    NSDictionary *_modeData;
}
@property (nonatomic, strong) UITableView* tableView;
@property (nonatomic, strong) NSMutableArray* mData;

@end

@implementation CRModeChoseVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"modeChose"];
    [self setSubView];
    [self getData];
    
    WPWeakSelf(self);
    [[NSNotificationCenter defaultCenter] addObserverForName:kDeviceSetModeNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification * _Nonnull notification) {
        WPStrongSelf(self);
        if (!strongself) return;
        [strongself.navigationController popViewControllerAnimated:YES];
        if ([strongself.delegate respondsToSelector:@selector(CRModeChoseVCDelegateSetMode:)]) {
            [strongself.delegate CRModeChoseVCDelegateSetMode:strongself->_modeData];
        }
    }];
}

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - Layout SubViews
- (void)setSubView
{
    UIButton *saveBtn = [[UIButton alloc] init];
    saveBtn.layer.cornerRadius = 34.f;
    [saveBtn setBackgroundColor:Color_Theme_CFE9EF];
    [saveBtn setTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"save"] forState:UIControlStateNormal];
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
#pragma mark - UITableViewDataSource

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
    CRModeItemCell *cell = [CRModeItemCell cellWithTableView:tableView];
    cell.delegate = self;
    NSDictionary *item = self.mData[indexPath.section];
    [cell configCellWithIndexPath:indexPath data:item selectedMode:_modeData[@"title"]];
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

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.section];
    return [_modeData[@"title"] isEqualToString: item[@"title"]] ? [CRModeItemCell selectedCellHeight]: [CRModeItemCell cellHeight];
}


#pragma mark - Custom Delegate
#pragma CRModeItemCellDelegate
- (void)crModeItemCellDelegateWithData:(NSDictionary *)data
{
    _modeData = data;
    [self.tableView reloadData];
}

#pragma mark - Event Response
- (void)saveClick
{
    NSDictionary *payload = @{
        @"switch_mode":@{
            @"mode":_modeData[@"modeValue"],
            @"clean_pre": _modeData[@"preValue"]
        }
    };
    WPBluetoothUtil *bluetoothUtil = [WPBluetoothUtil sharedUtil];
    [bluetoothUtil deviceSwitchModeWithData:payload];
}

#pragma mark - Network Requests
- (void)getData
{
    [self.mData addObjectsFromArray:@[
        @{
        @"title": @"Standard Mode",
        @"desc": @"Floor + Wall + Waterline \n multi-clean mode",
        @"icon": @"standard_mode",
        @"value": @(0),
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"Normal",@"icon":@"",@"value": @(1)},@{@"title":@"Turbo",@"icon":@"",@"value": @(2)}],
        @"preSelectedIdx": @(1),
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Floor Mode",
        @"desc": @"Floor single clean mode",
        @"icon": @"floor_mode",
        @"value": @(1),
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"Normal",@"icon":@"",@"value": @(1)},@{@"title":@"Turbo",@"icon":@"",@"value": @(2)}],
        @"preSelectedIdx": @(1),
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Wall Mode",
        @"desc": @"Wall single clean mode",
        @"icon": @"wall_mode",
        @"value": @(2),
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"Normal",@"icon":@"",@"value": @(1)},@{@"title":@"Turbo",@"icon":@"",@"value": @(2)}],
        @"preSelectedIdx": @(1),
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Waterline Mode",
        @"desc": @"Waterline single clean mode",
        @"icon": @"waterline_mode",
        @"value": @(3),
        @"bTitle": @"Preference",
        @"preferences": @[@{@"title":@"ECO",@"icon":@"",@"value": @(0)},@{@"title":@"Normal",@"icon":@"",@"value": @(1)},@{@"title":@"Turbo",@"icon":@"",@"value": @(2)}],
        @"preSelectedIdx": @(1),
        @"bDesc": @"Normal gear will take average cleaning time."
    },@{
        @"title": @"Max+ Mode",
        @"desc": @"murky water clean mode",
        @"icon": @"max+_mode",
        @"value": @(5),
        @"bTitle": @"Round Time Set",
        @"preferences": @[@{@"title":@"5min",@"icon":@"",@"value": @(5)},@{@"title":@"10min",@"icon":@"",@"value": @(10)},@{@"title":@"15min",@"icon":@"",@"value": @(15)}],
        @"preSelectedIdx": @(0),
        @"bDesc": @""
    },
     @{
        @"title": @"Area Mode",
        @"desc": @"Floor area & edge clean mode",
        @"icon": @"area_mode",
        @"value": @(4),
        @"bTitle": @"",
        @"preferences": @[],
        @"preSelectedIdx": @(0),
        @"bDesc": @""
    }
    ]];
    if (self.modeData != nil) {
        _modeData = self.modeData;
    }else{
        _modeData = @{
            @"title":@"Standard Mode",
            @"modeValue":@(0),
            @"preTitle":@"Normal",
            @"preValue":@(1),
        };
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
