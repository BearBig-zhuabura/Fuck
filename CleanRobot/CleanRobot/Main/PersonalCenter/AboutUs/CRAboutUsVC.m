//
//  CRAboutUsVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/27.
//

#import "CRAboutUsVC.h"
#import "CRCommonViews.h"
#import "CRNoIconItemCellView.h"
@interface CRAboutUsVC ()
{
    NSString *_currentVersion;
}
@property(nonatomic, strong)UILabel *versionLabel;
@property(nonatomic, strong)NSArray *mData;
@property (nonatomic, strong)NSMutableDictionary<NSNumber *, CRNoIconItemCellView *> *cellViewDict;
@property (nonatomic, strong)UIView *itemContainerView;
@end

@implementation CRAboutUsVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"aboutus"];
    self.cellViewDict = [NSMutableDictionary dictionary];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIImageView *logoImgV = [[UIImageView alloc]initWithImage:Image(@"logo")];
    [self.view addSubview:logoImgV];
    [logoImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(90);
        make.centerX.equalTo(self.view.mas_centerX);
    }];
    
    self.versionLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"version"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize14)];
    self.versionLabel.textAlignment = NSTextAlignmentCenter;
    [self.view addSubview:self.versionLabel];
    [self.versionLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(logoImgV.mas_bottom).offset(16);
        make.centerX.equalTo(self.view.mas_centerX);
    }];
    
    self.itemContainerView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.itemContainerView];
    [self.itemContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.versionLabel.mas_bottom).offset(40);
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
    [self getVersion];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{
    if(sender.view.tag == 1000) {
        
        [WPAlertView alertAppRatingWithTitle:[NSString stringWithFormat:@"%@\nBluetaniX App",[[WPLanguageUtil sharedManager]localizedStringForKey:@"rate"]] message:@"" primaryButtonTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"confirm"] secondaryButtonTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"cancel"] primaryAction:^(NSInteger score) {
            WPLog(@"分数---->%ld",score);
        } secondaryAction:^{
                
        }];
        
    }else if(sender.view.tag == 1001) {
        
        NSString *version = [NSString stringWithFormat:@"%@\nv%@", [[WPLanguageUtil sharedManager]localizedStringForKey:@"updateAlertTip"], _currentVersion];
        
        [WPAlertView alertWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"update"] message:version primaryButtonTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"confirm"] secondaryButtonTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"cancel"] primaryAction:^{
                    
        } secondaryAction:^{
            
        }];
        
    }else if(sender.view.tag == 1002) {
    }
}

#pragma mark - Network Requests
- (void)getVersion
{
    NSDictionary *infoDic = [[NSBundle mainBundle] infoDictionary];
    NSString *currentVersion = infoDic[@"CFBundleShortVersionString"];
    _currentVersion = currentVersion;
    WPLog(@"当前版本---%@",currentVersion);
    self.versionLabel.text = [NSString stringWithFormat:@"%@%@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"version"],currentVersion];
    [self refreshCellViewWithTag:1002 title:[[WPLanguageUtil sharedManager]localizedStringForKey:@"currentVersion"] subTitle:currentVersion];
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
                    @"title": @"encourageUs",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1000
                },
                @{
                    @"icon": @"",
                    @"title": @"checkforUpdate",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1001
                },
                @{
                    @"icon": @"",
                    @"title": @"currentVersion",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1002
                },
            ]
        }, nil];
    }
    return _mData;
}

@end
