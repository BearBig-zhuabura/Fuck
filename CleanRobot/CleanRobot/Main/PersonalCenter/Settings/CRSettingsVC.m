//
//  CRSettingsVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/26.
//

#import "CRSettingsVC.h"
#import "CRChangeLanguageVC.h"
#import "CRMessageSettingsVC.h"
#import "CRUnitSettingsVC.h"
#import "CRCommonViews.h"
#import "CRNoIconItemCellView.h"
#import "WPCacheUtil.h"
@interface CRSettingsVC ()<CRChangeLanguageVCDelegate>
{
    NSString *_language;
    NSString *_languageValue;
    BOOL _isChange;
}
@property(nonatomic, strong)NSArray *mData;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, CRNoIconItemCellView *> *cellViewDict;
@property (nonatomic, strong) UIView *itemContainerView;
@end

@implementation CRSettingsVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"setting"];
    self.cellViewDict = [NSMutableDictionary dictionary];
    _language = WPGetUserDefaults(WP_Language);
    _languageValue = WPGetUserDefaults(WP_LanguageValue);
    _isChange = NO;
    [self setSubView];
}

- (void)viewDidDisappear:(BOOL)animated
{
    [super viewDidDisappear:animated];
    if (_isChange) {
        if ([self.delegate respondsToSelector:@selector(crSettingsVCDelegateWithChangeLanguage)]) {
            [self.delegate crSettingsVCDelegateWithChangeLanguage];
        }
    }
}

#pragma mark - Layout SubViews

- (void)refreshTitle
{
    self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"setting"];
}

- (void)setSubView
{
    self.itemContainerView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.itemContainerView];
    [self.itemContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.height.offset(292);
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
            if (tag == 1001) {
                [sView configViewWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:sitem[@"title"]] subTitle:_language];
            }else{
                [sView configViewWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:sitem[@"title"]] subTitle:sitem[@"subTitle"]];
            }
            
            [view addSubview:sView];
            sView.userInteractionEnabled = YES;
            [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
            self.cellViewDict[@(tag)] = sView;
        }
        [self.itemContainerView addSubview:view];
    }
    
    [self getCacheData];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate
- (void)crChangeLanguageVCDelegateWithLanguage:(NSString *)language
{
    _language = language;
    _isChange = YES;
    [self refreshTitle];
    [self rebuildItemViews];
}

#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{
    if (sender.view.tag == 1003) {
        [WPAlertView alertWithTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"clearCache"] message:[[WPLanguageUtil sharedManager] localizedStringForKey:@"clearCacheTip"] primaryButtonTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"confirm"] secondaryButtonTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"cancel"] primaryAction:^{
            [WPCacheUtil clearAllCacheWithCompletion:^(BOOL success, NSError * _Nullable error) {
                if (success) {
                    [self refreshCellViewWithTag: 1003 title:[[WPLanguageUtil sharedManager]localizedStringForKey:@"clearCache"] subTitle:@"0Mb"];
                }
            }];
        } secondaryAction:^{
            
        }];
    }else if(sender.view.tag == 1001) {
        CRChangeLanguageVC *vc = [CRChangeLanguageVC new];
        vc.language = _language;
        vc.delegate = self;
        [self.navigationController pushViewController:vc animated:YES];
    }else if(sender.view.tag == 1000) {
        CRMessageSettingsVC *vc = [CRMessageSettingsVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }else if(sender.view.tag == 1002) {
        CRUnitSettingsVC *vc = [CRUnitSettingsVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

#pragma mark - Network Requests

- (void)getCacheData
{
    [WPCacheUtil getCacheSizeInMBWithCompletion:^(double cacheSize) {
        [self refreshCellViewWithTag: 1003 title:[[WPLanguageUtil sharedManager]localizedStringForKey:@"clearCache"] subTitle:[NSString stringWithFormat:@"%.1fMb",cacheSize]];
    }];
}


#pragma mark - Public Methods


#pragma mark - Private Methods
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
                    @"title": @"messageSetting",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1000
                },
                @{
                    @"icon": @"",
                    @"title": @"language",
                    @"subTitle": @"English",
                    @"isShowLine": @1,
                    @"tag": @1001
                },
                @{
                    @"icon": @"",
                    @"title": @"unitSetting",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1002
                },
            ]
        },@{
            @"items": @[
                @{
                    @"icon": @"",
                    @"title": @"clearCache",
                    @"subTitle": @"0Mb",
                    @"isShowLine": @0,
                    @"tag": @1003
                },
            ]
        }, nil];
    }
    return _mData;
}


@end
