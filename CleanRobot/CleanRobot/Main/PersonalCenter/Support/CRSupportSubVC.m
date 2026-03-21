//
//  CRSupportSubVC.m
//  CleanRobot
//
//  Created by YJKJ on 2026/2/9.
//

#import "CRSupportSubVC.h"
#import "CRTBItemCellView.h"
#import "CRCommonViews.h"
@interface CRSupportSubVC ()
@property(nonatomic, strong)NSArray *mData;
@end

@implementation CRSupportSubVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIView *itemView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:itemView];
    [itemView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.left.right.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
    
    CGFloat y = 0;
    for (int i = 0; i<self.mData.count; i++) {
        NSDictionary *item = self.mData[i];
        NSArray *sItems = item[@"items"];
        
        if (i>0) {
            NSDictionary *pitem = self.mData[i-1];
            NSArray *psItems = pitem[@"items"];
            y += 100*psItems.count + 12;
        }
        UIView *view = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
        view.frame = CGRectMake(20, y, Screen_W - 40, 100*sItems.count);
        [itemView addSubview:view];
        for (int j=0; j<sItems.count; j++) {
            NSDictionary *sitem = sItems[j];
            NSNumber *isShowLine = sitem[@"isShowLine"];
            NSInteger tag = [sitem[@"tag"] integerValue];
            CRTBItemCellView *sView = [[CRTBItemCellView alloc] initWithFrame:CGRectMake(0, 100*j, Screen_W-40, 100) isShowLine:[isShowLine isEqual:@1] isShowSubTitle: WPStrIsNotEmpty(sitem[@"subTitle"])];
            sView.tag = tag;
            [sView configViewWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:sitem[@"title"]] icon: sitem[@"icon"] subTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:sitem[@"subTitle"]]];
            [view addSubview:sView];
            sView.userInteractionEnabled = YES;
            [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
        }
    }
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{
    if(sender.view.tag == 1000) {
        [WPAlertView alertWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"authentication"] message:@"" inputTitles:@[[[WPLanguageUtil sharedManager]localizedStringForKey:@"enterProductSN"]] primaryButtonTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"confirm"] primaryInputAction:^(NSArray<NSString *> *inputContents) {
                    
        }];
        
    }else if(sender.view.tag == 1001) {
        [WPAlertView alertWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"warranty"] message:@"" inputTitles:@[[[WPLanguageUtil sharedManager]localizedStringForKey:@"enterProductSN"],[[WPLanguageUtil sharedManager]localizedStringForKey:@"enterOrderNumber"]] primaryButtonTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"confirm"] primaryInputAction:^(NSArray<NSString *> *inputContents) {
                    
        }];
    }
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
                    @"icon": @"authentication",
                    @"title": @"authentication",
                    @"subTitle": @"enterSerialNumber",
                    @"isShowLine": @0,
                    @"tag": @1000
                }
            ]
        },@{
            @"items": @[
                @{
                    @"icon": @"warranty",
                    @"title": @"warranty",
                    @"subTitle": @"enterOrderInfo",
                    @"isShowLine": @0,
                    @"tag": @1001
                }
            ]
        }, nil];
    }
    return _mData;
}


@end
