//
//  CRTaskRecordDetailVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import "CRTaskRecordDetailVC.h"
#import "CRCommonViews.h"
#import "CRTaskRecordDetailView.h"
@interface CRTaskRecordDetailVC ()
@property (nonatomic, strong)CRTaskRecordDetailView *recordDetailView;
@end

@implementation CRTaskRecordDetailVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"taskRecord"];
    [self setNav];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setNav
{
    UIButton *button = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"abort"] titleColor:Color_Theme_131F27 titleFont:PoppinsFontMedium(FontSize14) bgColor:Color_Theme_CFE9EF radius:16.f borderWidth:0 borderColor:Color_Clear];
    button.frame = CGRectMake(0, 0, 72, 32);
    [button addTarget:self action:@selector(abortClick) forControlEvents:UIControlEventTouchUpInside];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:button];
}
- (void)setSubView
{
    [self.view addSubview:self.recordDetailView];
    [self.recordDetailView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        make.left.right.equalTo(self.view).inset(20);
    }];
    [self.recordDetailView configViewWithRecordData:@[
        @{@"title":@"Duration", @"val1": @"1",@"val2":@"59", @"val1Unit":@" h ",@"val2Unit":@" mins",@"isDouble":@"1"},
        @{@"title":@"Area", @"val1": @"546",@"val2":@"", @"val1Unit":@" ft²",@"val2Unit":@"",@"isDouble":@"0"},
        @{@"title":@"Filter", @"val1": @"2321",@"val2":@"", @"val1Unit":@" cf²",@"val2Unit":@"",@"isDouble":@"0"},
    ]];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)abortClick
{
    [WPAlertView alertWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"abortTask"] message: [[WPLanguageUtil sharedManager]localizedStringForKey:@"abortTaskTip"] primaryButtonTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"abort"] secondaryButtonTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"cancel"] primaryAction:^{
            
    } secondaryAction:^{
        
    }];
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (CRTaskRecordDetailView*)recordDetailView
{
    if (!_recordDetailView) {
        _recordDetailView = [[CRTaskRecordDetailView alloc] initWithFrame:CGRectZero];
    }
    return _recordDetailView;
}

@end
