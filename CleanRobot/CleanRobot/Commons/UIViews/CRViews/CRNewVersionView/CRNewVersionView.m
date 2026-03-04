//
//  CRNewVersionView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/4.
//

#import "CRNewVersionView.h"
#import "CRCommonViews.h"
@interface CRNewVersionView()
@property (nonatomic,strong) NSDictionary *data;
@property (nonatomic, strong) UIView *contentView;
@end

@implementation CRNewVersionView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame data:(NSDictionary *)data
{
    if (self = [super initWithFrame:frame]) {
        self.data = data;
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
    contentView.frame = CGRectMake(0, self.bounds.size.height, self.bounds.size.width, 436);
    
    [self addSubview:contentView];
    self.contentView = contentView;
    
    UILabel *versionLabel = [CRCommonViews createTitleLabelWithText:self.data[@"version"] textColor:Color_Theme_131F27 textFont:PoppinsFontLight(FontSize50)];
    
    UILabel *subLabel = [CRCommonViews createTitleLabelWithText:@"New version found" textColor:Color_Theme_131F27 textFont:PoppinsFontSemiBold(FontSize16)];
    
    UILabel *descLabel = [CRCommonViews createTitleLabelWithText:@"Update Content:" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    
    UILabel *contentLabel = [CRCommonViews createDescLabelWithText:self.data[@"content"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    
    UIButton *updateNowBtn = [CRCommonViews createOpButtonWithTitle:@"Update now" titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Clear];
    updateNowBtn.frame = CGRectMake(40, contentView.size.height - 198, self.bounds.size.width-80, 68);
    [contentView addSubview:updateNowBtn];
    
    UIButton *updateLaterBtn = [CRCommonViews createOpButtonWithTitle:@"Update later" titleColor:Color_Theme_131F27 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_White radius:34.f borderWidth:1.f borderColor:Color_Theme_131F27_10];
    updateLaterBtn.frame = CGRectMake(40, contentView.size.height - 114, self.bounds.size.width-80, 68);
    [contentView addSubview:updateLaterBtn];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
+ (void)showWithData:(NSDictionary *)data
{
    CRNewVersionView *view = [[CRNewVersionView alloc] initWithFrame:[UIScreen mainScreen].bounds data:data];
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
        self.contentView.frame = CGRectMake(0, self.bounds.size.height - 436, self.bounds.size.width, 436);
    }];
}

- (void)dismissAnimation
{
    [UIView animateWithDuration:0.3 animations:^{
        self.contentView.frame = CGRectMake(0, self.bounds.size.height, self.bounds.size.width, 436);
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

#pragma mark - Setters


#pragma mark - Getters



@end
