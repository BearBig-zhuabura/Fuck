//
//  CRTaskRecordVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/30.
//

#import "CRTaskRecordVC.h"
#import "CRTaskRecordDetailVC.h"
#import "CRDeviceWorkTimeAndAreaView.h"
#import "CRCommonViews.h"
#import "CRTaskRecordItemCell.h"
#import "WPCommandUtil.h"
#import "CRDeviceModel.h"
@interface CRTaskRecordVC ()<UITableViewDelegate,UITableViewDataSource>

@property(nonatomic, strong)CRDeviceWorkTimeAndAreaView *timeAndAreaView;
@property(nonatomic, strong)UITableView* tableView;
@property(nonatomic, strong)NSMutableArray* mData;

@end
static NSInteger pageIndex = 1;
@implementation CRTaskRecordVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"taskRecord"];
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
    
    UIButton *opBtn = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"clearHistory"] titleColor:Color_Theme_FF4433 titleFont:PoppinsFontRegular(20) bgColor:Color_Clear radius:34.f borderWidth:1.f borderColor:Color_Theme_FF4433];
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

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRTaskRecordDetailVC *vc = [CRTaskRecordDetailVC new];
    [self.navigationController pushViewController:vc animated:YES];
}

- (UIView*)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView *view = [[UIView alloc] init];
    view.backgroundColor = Color_MainBg;
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectZero];
    label.textColor = Color_Theme_131F27;
    label.font = PoppinsFontRegular(FontSize16);
    [view addSubview:label];
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(view).inset(20);
        make.centerY.equalTo(view);
    }];
    if (section == 0) {
        label.text = [[WPLanguageUtil sharedManager]localizedStringForKey:@"taskUnfinished"];
    }else{
        label.text = [[WPLanguageUtil sharedManager]localizedStringForKey:@"taskHistory"];
    }
    return view;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 40;
}

- (UIView*)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section
{
    return  [UIView new];
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section
{
    return 0;
}


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)opClick
{
    [WPAlertView alertWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"taskClearHistory"] message:[[WPLanguageUtil sharedManager] localizedStringForKey:@"taskClearHistoryTip"] primaryButtonTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"confirm"] secondaryButtonTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"cancel"] primaryAction:^{
            
    } secondaryAction:^{
        
    }];
}

#pragma mark - Network Requests
- (void)getData
{
    pageIndex = 1;
    
    [WPCommandUtil getCleanLogWithDeviceId:self.model.deviceId page:pageIndex result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令get_clean_log的返回数据：%@",result);
        
    }];
    
    
    [self.tableView.mj_header endRefreshing];
    [self.tableView reloadData];
}

- (void)getMoreItemData
{
    pageIndex++;
    
    [WPCommandUtil getCleanLogWithDeviceId:self.model.deviceId page:pageIndex result:^(NSDictionary * _Nonnull result) {
        WPLog(@"收到了下发指令get_clean_log的返回数据：%@",result);
        
    }];
    
    [self.tableView.mj_footer endRefreshing];
    [self.tableView reloadData];
}

#pragma mark - Public Methods


#pragma mark - Private Methods
// 上拉加载更多在里面做延迟处理，解决渲染慢时 一次加载过多的问题
- (void)loadMoreData
{
    [[self class] cancelPreviousPerformRequestsWithTarget:self selector:@selector(getMoreItemData) object:nil];
    [self performSelector:@selector(getMoreItemData) withObject:nil afterDelay:1.f];
}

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
        _tableView.sectionHeaderTopPadding = 0;
        WPWeakSelf(self);
        _tableView.mj_header = [MJRefreshGifHeader headerWithRefreshingBlock:^{
            [weakself getData];
        }];
        
        _tableView.mj_footer = [MJRefreshFooter footerWithRefreshingBlock:^{
            [weakself loadMoreData];
        }];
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
