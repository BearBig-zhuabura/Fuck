//
//  CRSupportVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/26.
//

#import "CRSupportVC.h"
#import "CRSupportSubVC.h"
#import "CRTBItemCellView.h"
#import "CRLRItemCellView.h"
#import "CRCommonViews.h"
@interface CRSupportVC ()
@property(nonatomic, strong)NSArray *mData;
@end

@implementation CRSupportVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"support"];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIScrollView *scrollView = [[UIScrollView alloc] init];
    scrollView.showsVerticalScrollIndicator = NO;
    [self.view addSubview:scrollView];
    
    [scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    UIView *contentView = [[UIView alloc] init];
    [scrollView addSubview:contentView];
    [contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(scrollView);
        make.width.equalTo(scrollView);
    }];
    
    UIView *itemView = [[UIView alloc] initWithFrame:CGRectZero];
    [contentView addSubview:itemView];
    
    [itemView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contentView).offset(12);
        make.left.right.equalTo(contentView);
        make.height.offset(288);
    }];
    
    CGFloat y = 0;
    for (int i = 0; i<self.mData.count; i++) {
        NSDictionary *item = self.mData[i];
        NSArray *sItems = item[@"items"];
        
        if (i>0) {
            NSDictionary *pitem = self.mData[i-1];
            NSArray *psItems = pitem[@"items"];
            y += 88*psItems.count + 12;
        }
        UIView *view = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
        view.frame = CGRectMake(20, y, Screen_W - 40, 88*sItems.count);
        [itemView addSubview:view];
        for (int j=0; j<sItems.count; j++) {
            NSDictionary *sitem = sItems[j];
            NSNumber *isShowLine = sitem[@"isShowLine"];
            NSInteger tag = [sitem[@"tag"] integerValue];
            CRTBItemCellView *sView = [[CRTBItemCellView alloc] initWithFrame:CGRectMake(0, 88*j, Screen_W-40, 88) isShowLine:[isShowLine isEqual:@1] isShowSubTitle: WPStrIsNotEmpty(sitem[@"subTitle"])];
            sView.tag = tag;
            [sView configViewWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:sitem[@"title"]] icon: sitem[@"icon"] subTitle:sitem[@"subTitle"]];
            [view addSubview:sView];
            sView.userInteractionEnabled = YES;
            [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
        }
    }
    
    CRLRItemCellView *contactNumberView = [[CRLRItemCellView alloc] initWithFrame:CGRectZero isShowLine:YES isShowSubTitle:YES isShowTipTitle:YES];
    [contactNumberView configViewWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"contactNumber"] subTitle:@"400-800-888999" tipTitle:@"Mon-Fri 09:00AM-18:00PM EST" icon:@"contact_number"];
    [contentView addSubview:contactNumberView];
    [contactNumberView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(itemView.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(100);
    }];
    
    CRLRItemCellView *emailAddrView = [[CRLRItemCellView alloc] initWithFrame:CGRectZero isShowLine:NO isShowSubTitle:YES isShowTipTitle:NO];
    [emailAddrView configViewWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"emailAddress"] subTitle:@"service@bluetanix.com" tipTitle:@"" icon:@"email_addr"];
    [contentView addSubview:emailAddrView];
    [emailAddrView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(contactNumberView.mas_bottom).offset(12);
        make.left.right.equalTo(contentView).inset(20);
        make.height.offset(100);
        make.bottom.equalTo(contentView).offset(-20);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{
    if(sender.view.tag == 1000) {
        CRSupportSubVC *vc = [CRSupportSubVC new];
        [self.navigationController pushViewController:vc animated:YES];
    }else if(sender.view.tag == 1001) {
        
    }else if(sender.view.tag == 1002) {
        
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
                    @"icon": @"verification",
                    @"title": @"verification",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1000
                }
            ]
        },@{
            @"items": @[
                @{
                    @"icon": @"after_sales",
                    @"title": @"afterSales",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1001
                }
            ]
        },@{
            @"items": @[
                @{
                    @"icon": @"live_chat",
                    @"title": @"liveChat",
                    @"subTitle": @"Mon-Fri 09:00AM-18:00PM EST",
                    @"isShowLine": @0,
                    @"tag": @1002
                },
            ]
        }, nil];
    }
    return _mData;
}

@end
