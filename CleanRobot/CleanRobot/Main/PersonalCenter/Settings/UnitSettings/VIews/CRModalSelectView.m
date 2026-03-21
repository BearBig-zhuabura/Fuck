//
//  CRModalSelectView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import "CRModalSelectView.h"
#import "CRModalSelectCell.h"
#import "CRCommonViews.h"
@interface CRModalSelectView()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, copy) NSString *title;
@property (nonatomic, strong) NSArray *mData;
@property (nonatomic, copy) NSString *value;
@property (nonatomic, copy) CRModalSelectCompletion completion;
@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UITableView *tableView;

@end

@implementation CRModalSelectView


#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame
                        title:(NSString *)title
                   dataSource:(NSArray *)dataSource
                        value:(NSString*)value
                   completion:(CRModalSelectCompletion)completion
{
    if (self = [super initWithFrame:frame]) {
        self.title = title;
        self.mData = dataSource;
        self.value = value;
        self.completion = completion;
        [self layoutCustomViews];
        [self showAnimation];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
    UIView *contentView = [CRCommonViews createCircleViewWithBgColor:Color_White radius:0.f];
    if ([self.title isEqualToString:[[WPLanguageUtil sharedManager]localizedStringForKey:@"measurementSystem"]]) {
        contentView.frame = CGRectMake(0, self.bounds.size.height, self.bounds.size.width, 400);
    }else{
        contentView.frame = CGRectMake(0, self.bounds.size.height, self.bounds.size.width, 300);
    }
    
    [self addSubview:contentView];
    self.contentView = contentView;
    
    UILabel *titleLabel = [CRCommonViews createTitleLabelWithText:self.title textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize16)];
    titleLabel.frame = CGRectMake(0, 20, self.bounds.size.width, 24);
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [contentView addSubview:titleLabel];
    
    if ([self.title isEqualToString:[[WPLanguageUtil sharedManager]localizedStringForKey:@"measurementSystem"]]) {
        self.tableView.frame = CGRectMake(0, 60, self.bounds.size.width, 280);
    }else{
        self.tableView.frame = CGRectMake(0, 60, self.bounds.size.width, 180);
    }
    
    [contentView addSubview:self.tableView];
    
    UIView *lineView = [CRCommonViews createLineViewWithBgColor:Color_MainBg];
    if ([self.title isEqualToString:[[WPLanguageUtil sharedManager]localizedStringForKey:@"measurementSystem"]]) {
        lineView.frame = CGRectMake(0, 325, self.bounds.size.width, 10);
    }else{
        lineView.frame = CGRectMake(0, 225, self.bounds.size.width, 10);
    }
    [contentView addSubview:lineView];
    
    UIButton *cancelBtn = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"cancel"] titleColor:Color_Theme_131F27 titleFont:PoppinsFontRegular(FontSize14) bgColor:Color_White radius:0.f borderWidth:0.f borderColor:Color_Clear];
    
    if ([self.title isEqualToString:[[WPLanguageUtil sharedManager]localizedStringForKey:@"measurementSystem"]]) {
        cancelBtn.frame = CGRectMake(0, 335, self.bounds.size.width, 50);
    }else{
        cancelBtn.frame = CGRectMake(0, 235, self.bounds.size.width, 50);
    }
    [cancelBtn addTarget:self action:@selector(cancelClick) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:cancelBtn];
}


#pragma mark - System Delegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.mData.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRModalSelectCell *cell = [CRModalSelectCell cellWithTableView:tableView];
    NSDictionary *item = self.mData[indexPath.row];
    [cell configCellWithIndexPath:indexPath title:item[@"title"] value:self.value];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.row];
    self.value = item[@"value"];
    [tableView reloadData];
    
    if (self.completion) {
        self.completion(indexPath.row, item[@"value"]);
    }
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self dismissAnimation];
    });
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.row];
    return item[@"value"]  == self.value ? [CRModalSelectCell selCellHeight]: [CRModalSelectCell cellHeight];
}

#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)cancelClick
{
    [self dismissAnimation];
}

#pragma mark - Network Requests


#pragma mark - Public Methods
+ (void)showWithTitle:(NSString *)title
           dataSource:(NSArray *)dataSource
                value:(NSString*)value
           completion:(CRModalSelectCompletion)completion
{
    CRModalSelectView *view = [[CRModalSelectView alloc] initWithFrame:[UIScreen mainScreen].bounds title:title dataSource:dataSource value:value completion:completion];
    UIWindow *keyWindow = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            if (windowScene.windows.count > 0) {
                keyWindow = windowScene.windows.firstObject;
                break;
            }
        }
    }
    [keyWindow addSubview:view];

}

#pragma mark - Private Methods
- (void)showAnimation
{
    [UIView animateWithDuration:0.3 animations:^{
        if ([self.title isEqualToString:[[WPLanguageUtil sharedManager]localizedStringForKey:@"measurementSystem"]]) {
            self.contentView.frame = CGRectMake(0, self.bounds.size.height - 400, self.bounds.size.width, 400);
        }else{
            self.contentView.frame = CGRectMake(0, self.bounds.size.height - 300, self.bounds.size.width, 300);
        }
    }];
}

- (void)dismissAnimation
{
    [UIView animateWithDuration:0.3 animations:^{
        if ([self.title isEqualToString:[[WPLanguageUtil sharedManager]localizedStringForKey:@"measurementSystem"]]) {
            self.contentView.frame = CGRectMake(0, self.bounds.size.height, self.bounds.size.width, 400);
        }else{
            self.contentView.frame = CGRectMake(0, self.bounds.size.height, self.bounds.size.width, 300);
        }
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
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


@end
