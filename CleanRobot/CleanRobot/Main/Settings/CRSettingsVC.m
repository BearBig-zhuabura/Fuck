//
//  CRSettingsVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/26.
//

#import "CRSettingsVC.h"
#import "CRCommonViews.h"
#import "CRNoIconItemCellView.h"
@interface CRSettingsVC ()
@property(nonatomic, strong)NSArray *mData;
@end

@implementation CRSettingsVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = NSLocalizedString(@"setting", nil);
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIView *itemView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:itemView];
    [itemView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.height.offset(292);
    }];
    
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
            CRNoIconItemCellView *sView = [[CRNoIconItemCellView alloc] initWithFrame:CGRectMake(0, 64*j, view.width, 64) isShowLine:[isShowLine isEqual:@1]];
            sView.tag = [sitem[@"tag"] integerValue];
            [sView configViewWithTitle:sitem[@"title"] subTitle:sitem[@"subTitle"]];
            [view addSubview:sView];
            sView.userInteractionEnabled = YES;
            [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
        }
        [itemView addSubview:view];
    }
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{

}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (NSArray*)mData
{
    if (!_mData) {
        _mData = [[NSArray alloc] initWithObjects:@{
            @"items": @[
                @{
                    @"icon": @"",
                    @"title": @"Message Setting",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1000
                },
                @{
                    @"icon": @"",
                    @"title": @"Language",
                    @"subTitle": @"English",
                    @"isShowLine": @1,
                    @"tag": @1001
                },
                @{
                    @"icon": @"",
                    @"title": @"Unit Settings",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1002
                },
            ]
        },@{
            @"items": @[
                @{
                    @"icon": @"",
                    @"title": @"Clear Cache",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1003
                },
            ]
        }, nil];
    }
    return _mData;
}


@end
