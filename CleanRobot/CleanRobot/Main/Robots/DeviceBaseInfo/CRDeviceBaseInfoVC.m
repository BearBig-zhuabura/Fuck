//
//  CRDeviceBaseInfoVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import "CRDeviceBaseInfoVC.h"
#import "CRDeviceBaseInfoItemCell.h"
#import "CRCommonViews.h"
@interface CRDeviceBaseInfoVC ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic, strong) UITableView* tableView;
@property (nonatomic, strong) NSMutableArray* mData;

@end

@implementation CRDeviceBaseInfoVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"deviceInfomation"];
    [self setSubView];
    [self getData];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIButton *copyBtn = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"copyAll"] titleColor:Color_Theme_131F27 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_CFE9EF radius:34.f borderWidth:0 borderColor:Color_Clear];
    [copyBtn addTarget:self action:@selector(copyAllClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:copyBtn];
    [copyBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.offset(68);
    }];
    
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.left.right.equalTo(self.view);
        make.bottom.equalTo(copyBtn.mas_top).offset(-12);
    }];
}

#pragma mark - System Delegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.mData.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRDeviceBaseInfoItemCell *cell = [CRDeviceBaseInfoItemCell cellWithTableView:tableView];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return [CRDeviceBaseInfoItemCell cellHeight];
}
#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)copyAllClick
{
    
}

#pragma mark - Network Requests
- (void)getData
{
    [self.mData addObjectsFromArray:@[@{@"title": @""},@{@"title": @""},@{@"title": @""}]];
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
