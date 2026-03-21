//
//  CRMeFuncView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import "CRMeFuncView.h"
#import "CRCommonViews.h"
@interface CRMeFuncView()
@property(nonatomic, strong)NSArray *dataArr;
@end

@implementation CRMeFuncView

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
    CGFloat w = (Screen_W - 56)/3;
    CGFloat h = w*95/106;
    for (int i = 0; i<self.dataArr.count; i++) {
        NSDictionary *func = self.dataArr[i];
        UIView *funcView = [CRCommonViews createCircleViewWithBgColor:Color_Theme_131F27 radius:16.f];
        funcView.tag = i;
        funcView.frame = CGRectMake(8*i + w*i, 0, w, h);
        [self addSubview:funcView];
        UIImageView *iconImgv = [[UIImageView alloc] initWithImage:Image(func[@"icon"])];
        UILabel *titleLabel = [CRCommonViews createTitleLabelWithText: [[WPLanguageUtil sharedManager] localizedStringForKey:func[@"title"]] textColor:Color_White textFont:PoppinsFontMedium(FontSize12)];
        titleLabel.textAlignment = NSTextAlignmentCenter;
        [funcView addSubview:iconImgv];
        [funcView addSubview:titleLabel];
        
        [iconImgv mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.offset(24);
            make.top.equalTo(funcView).offset(20);
            make.centerX.equalTo(funcView);
        }];
        [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(funcView).inset(10);
            make.top.equalTo(iconImgv.mas_bottom).offset(6);
        }];
        
        funcView.userInteractionEnabled = YES;
        [funcView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(funcTap:)]];
    }
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)funcTap:(UITapGestureRecognizer*)sender
{
    if ([self.delegate respondsToSelector:@selector(crMeFuncViewDelegateClick:)]) {
        [self.delegate crMeFuncViewDelegateClick:sender.view.tag];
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
- (NSArray*)dataArr
{
    if (!_dataArr) {
        _dataArr = [[NSArray alloc] initWithObjects:@{
            @"title": @"messageCenter",
            @"icon": @"message",
        },@{
            @"title": @"supportAssistance",
            @"icon": @"support",
        },@{
            @"title": @"accountManagement",
            @"icon": @"me_info",
        }, nil];
    }
    return _dataArr;
}


@end
