//
//  CRTaskRecordVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/30.
//

#import "CRTaskRecordVC.h"
#import "CRDeviceWorkTimeAndAreaView.h"
#import "CRCommonViews.h"
#import "CRTaskRecordItemCell.h"
@interface CRTaskRecordVC ()<UITableViewDelegate,UITableViewDataSource>

@property(nonatomic, strong)CRDeviceWorkTimeAndAreaView *timeAndAreaView;
@property(nonatomic, strong)UITableView* tableView;
@property(nonatomic, strong)NSMutableArray* mData;

@end

@implementation CRTaskRecordVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = NSLocalizedString(@"taskRecord", nil);
    [self setSubView];
    [self getData];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    [self.view addSubview:self.timeAndAreaView];
    [self.timeAndAreaView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.left.right.equalTo(self.view).inset(20);
        make.height.offset(95);
    }];
    
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.timeAndAreaView.mas_bottom);
        make.left.right.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom).offset(-68);
    }];
    
    UIButton *opBtn = [CRCommonViews createOpButtonWithTitle:NSLocalizedString(@"clearHistory", nil) titleColor:Color_Theme_FF4433 titleFont:PoppinsFontRegular(20) bgColor:Color_Clear radius:34.f borderWidth:1.f borderColor:Color_Theme_FF4433];
    [opBtn addTarget:self action:@selector(opClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:opBtn];
    [opBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.offset(68);
    }];
}

#pragma mark - System Delegate
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (section == 0) {
        return 1;
    }else{
        return 3;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRTaskRecordItemCell *cell = [CRTaskRecordItemCell cellWithTableView:tableView];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return [CRTaskRecordItemCell cellHeight];
}

- (UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 20)];
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectZero];
    label.textColor = Color_Theme_131F27;
    label.font = PoppinsFontRegular(FontSize16);
    [view addSubview:label];
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(view).offset(20);
        make.top.bottom.equalTo(view);
        make.right.equalTo(view).offset(-20);
    }];
    if (section == 0) {
        label.text = @"Task Unfinished";
    }else{
        label.text = @"Task History";
    }
    return view;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 20;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section
{
    return 0;
}

#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)opClick
{
    
}

#pragma mark - Network Requests
- (void)getData
{
    [self.tableView reloadData];
}

#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (CRDeviceWorkTimeAndAreaView*)timeAndAreaView
{
    if (!_timeAndAreaView) {
        _timeAndAreaView = [[CRDeviceWorkTimeAndAreaView alloc] initWithFrame:CGRectZero bgColor:Color_Theme_CFE9EF isHiddenRight:YES];
    }
    return _timeAndAreaView;
}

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
