//
//  CRMeItemsView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import "CRMeItemsView.h"
#import "CRItemCellView.h"
#import "CRCommonViews.h"
@interface CRMeItemsView()
@property(nonatomic, strong)NSArray *mData;
@end

@implementation CRMeItemsView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    for (int i = 0; i<self.mData.count; i++) {
        NSDictionary *item = self.mData[i];
        NSArray *sItems = item[@"items"];
        UIView *view = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
        CGFloat y = 0;
        if (i>0) {
            NSDictionary *pitem = self.mData[i-1];
            NSArray *psItems = pitem[@"items"];
            y = 64*psItems.count;
        }
        view.frame = CGRectMake(0, 12*i + y, Screen_W-40, sItems.count*64);
        for (int j=0; j<sItems.count; j++) {
            NSDictionary *sitem = sItems[j];
            NSNumber *isShowLine = sitem[@"isShowLine"];
            CRItemCellView *sView = [[CRItemCellView alloc] initWithFrame:CGRectMake(0, 64*j, view.width, 64) isShowLine:[isShowLine isEqual:@1]];
            sView.tag = [sitem[@"tag"] integerValue];
            [sView configViewWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:sitem[@"title"]] icon:sitem[@"icon"] isGraying:NO];
            [view addSubview:sView];
            sView.userInteractionEnabled = YES;
            [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
        }
        [self addSubview:view];
    }
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{
    if ([self.delegate respondsToSelector:@selector(crMeItemsViewDelegateClick:)]) {
        [self.delegate crMeItemsViewDelegateClick:sender.view.tag];
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configView
{
    
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (NSArray*)mData
{
    if (!_mData) {
        _mData = [[NSArray alloc] initWithObjects:@{
            @"items": @[
                @{
                    @"title": @"settings",
                    @"icon": @"setting",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag":@1000
                },
                @{
                    @"title": @"privacySecurity",
                    @"icon": @"privacy",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag":@1001
                },
            ]
        },@{
            @"items": @[
                @{
                    @"title": @"aboutus",
                    @"icon": @"aboutus",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag":@1002
                },
            ]
        }, nil];
    }
    return _mData;
}


@end
