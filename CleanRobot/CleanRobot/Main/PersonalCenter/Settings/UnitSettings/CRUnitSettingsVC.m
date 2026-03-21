//
//  CRUnitSettingsVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import "CRUnitSettingsVC.h"
#import "CRCommonViews.h"
#import "CRNoIconItemCellView.h"
#import "CRModalSelectView.h"
@interface CRUnitSettingsVC ()
{
    NSString *_timeFormat;
    NSString *_temperatureUnit;
    NSString *_measurementSystem;
}
@property(nonatomic, strong)NSArray *mData;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, CRNoIconItemCellView *> *cellViewDict;
@property (nonatomic, strong) UIView *itemContainerView;

@end

@implementation CRUnitSettingsVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"unitSetting"];
    self.cellViewDict = [NSMutableDictionary dictionary];
    _timeFormat = [[WPLanguageUtil sharedManager]localizedStringForKey:@"24hour"];
    _temperatureUnit = @"℃";
    _measurementSystem = [[WPLanguageUtil sharedManager]localizedStringForKey:@"us"];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    self.itemContainerView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.itemContainerView];
    [self.itemContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.height.offset(194);
    }];
    
    [self rebuildItemViews];
}

- (void)rebuildItemViews
{
    // 清空原有视图和字典，避免重复
    [self.itemContainerView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [self.cellViewDict removeAllObjects];
    
    CGFloat y = 0;
    for (int i = 0; i<self.mData.count; i++) {
        NSDictionary *item = self.mData[i];
        NSArray *sItems = item[@"items"];
        UIView *view = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
        if (i>0) {
            NSDictionary *pitem = self.mData[i-1];
            NSArray *psItems = pitem[@"items"];
            y += 64*psItems.count;
        }
        view.frame = CGRectMake(0, 12*i + y, Screen_W-40, sItems.count*64);
        for (int j=0; j<sItems.count; j++) {
            NSDictionary *sitem = sItems[j];
            NSNumber *isShowLine = sitem[@"isShowLine"];
            NSInteger tag = [sitem[@"tag"] integerValue];
            CRNoIconItemCellView *sView = [[CRNoIconItemCellView alloc] initWithFrame:CGRectMake(0, 64*j, view.width, 64) isShowLine:[isShowLine isEqual:@1]];
            sView.tag = tag;
            [sView configViewWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:sitem[@"title"]] subTitle:sitem[@"subTitle"]];
            [view addSubview:sView];
            sView.userInteractionEnabled = YES;
            [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
            self.cellViewDict[@(tag)] = sView;
        }
        [self.itemContainerView addSubview:view];
    }
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{
    NSString *title = @"";
    NSString *value = @"";
    NSArray * data = nil;
    if(sender.view.tag == 1000) {
        title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"timeFormat"];
        value = _timeFormat;
        data = @[@{@"title":[[WPLanguageUtil sharedManager]localizedStringForKey:@"12hour"], @"value":[[WPLanguageUtil sharedManager]localizedStringForKey:@"12hour"]},@{@"title":[[WPLanguageUtil sharedManager]localizedStringForKey:@"24hour"], @"value":[[WPLanguageUtil sharedManager]localizedStringForKey:@"24hour"]}];
    }else if(sender.view.tag == 1001) {
        title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"temperatureUnit"];
        value = _temperatureUnit;
        data = @[@{@"title":@"℃", @"value":@"℃"},@{@"title":@"°F", @"value":@"°F"}];
    }else if(sender.view.tag == 1002) {
        title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"measurementSystem"];
        value = _measurementSystem;
        data = @[@{@"title":[[WPLanguageUtil sharedManager]localizedStringForKey:@"us"], @"value":[[WPLanguageUtil sharedManager]localizedStringForKey:@"us"]},@{@"title":[[WPLanguageUtil sharedManager]localizedStringForKey:@"metricUnits"], @"value":[[WPLanguageUtil sharedManager]localizedStringForKey:@"metricUnits"]},@{@"title":[[WPLanguageUtil sharedManager]localizedStringForKey:@"imperialUnits"], @"value":[[WPLanguageUtil sharedManager]localizedStringForKey:@"imperialUnits"]}];
    }
    
    [self showBottomModalWithTag:sender.view.tag title:title data:data value:value];
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods

- (void)showBottomModalWithTag:(NSInteger)tag title:(NSString*)title data:(NSArray*)data value:(NSString*)value
{
    [CRModalSelectView showWithTitle:title
                          dataSource:data
                       value:value
                          completion:^(NSInteger selectedIndex, NSString *selectedValue) {
        if (tag == 1000) {
            self->_timeFormat = selectedValue;
        }else if(tag == 1001) {
            self->_temperatureUnit = selectedValue;
        }else{
            self->_measurementSystem = selectedValue;
        }
        [self refreshCellViewWithTag:tag title:title subTitle:selectedValue];
    }];
}

/// 刷新指定tag的cell视图
- (void)refreshCellViewWithTag:(NSInteger)targetTag title:(NSString*)title subTitle:(NSString*)subTitle
{
    CRNoIconItemCellView *cellView = self.cellViewDict[@(targetTag)];
    if (!cellView) {
        [self rebuildItemViews];
        return;
    }
    [cellView configViewWithTitle:title subTitle:subTitle];
}

#pragma mark - Setters


#pragma mark - Getters
- (NSArray*)mData
{
    if (!_mData) {
        _mData = [[NSArray alloc] initWithObjects:@{
            @"items": @[
                @{
                    @"icon": @"",
                    @"title": @"timeFormat",
                    @"subTitle": [[WPLanguageUtil sharedManager]localizedStringForKey:@"24hour"],
                    @"isShowLine": @1,
                    @"tag": @1000
                },
                @{
                    @"icon": @"",
                    @"title": @"temperatureUnit",
                    @"subTitle": @"°C",
                    @"isShowLine": @1,
                    @"tag": @1001
                },
                @{
                    @"icon": @"",
                    @"title": @"measurementSystem",
                    @"subTitle": [[WPLanguageUtil sharedManager]localizedStringForKey:@"us"],
                    @"isShowLine": @0,
                    @"tag": @1002
                },
            ]
        }, nil];
    }
    return _mData;
}

@end
