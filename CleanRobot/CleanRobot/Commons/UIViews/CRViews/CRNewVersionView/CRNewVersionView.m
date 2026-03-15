//
//  CRNewVersionView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/4.
//

#import "CRNewVersionView.h"
#import "CRCommonViews.h"
@interface CRNewVersionView()
{
    CRNewVersionViewUpdateAction _updateAction;
}
@property (nonatomic,strong) NSDictionary *data;
@property (nonatomic, strong) UIView *contentView;
@end

@implementation CRNewVersionView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame data:(NSDictionary *)data action:(CRNewVersionViewUpdateAction)action
{
    if (self = [super initWithFrame:frame]) {
        self.data = data;
        _updateAction = action;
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
    versionLabel.frame = CGRectMake(48, 48, self.bounds.size.width-138, 50);
    [contentView addSubview:versionLabel];
    
    UILabel *subLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"newVersionFound"] textColor:Color_Theme_131F27 textFont:PoppinsFontSemiBold(FontSize16)];
    subLabel.frame = CGRectMake(48, 108, self.bounds.size.width-138, 16);
    [contentView addSubview:subLabel];
    
    UILabel *descLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"updateContent"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    descLabel.frame = CGRectMake(48, 144, self.bounds.size.width-138, 12);
    [contentView addSubview:descLabel];
    
    UIImageView *imgV = [[UIImageView alloc] initWithImage:Image(@"version_update")];
    imgV.frame = CGRectMake(self.bounds.size.width-128, 24, 128, 128);
    [contentView addSubview:imgV];
    
    UILabel *contentLabel = [CRCommonViews createDescLabelWithText:self.data[@"content"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    contentLabel.frame = CGRectMake(48, 166, self.bounds.size.width-96, contentView.size.height - 208 - 166);
    [contentView addSubview:contentLabel];
    
    UIButton *updateNowBtn = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"updateNow"] titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Clear];
    updateNowBtn.frame = CGRectMake(40, contentView.size.height - 198, self.bounds.size.width-80, 68);
    [updateNowBtn addTarget:self action:@selector(updateNowClick) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:updateNowBtn];
    
    UIButton *updateLaterBtn = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"updateLater"] titleColor:Color_Theme_131F27 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_White radius:34.f borderWidth:1.f borderColor:Color_Theme_131F27_10];
    updateLaterBtn.frame = CGRectMake(40, contentView.size.height - 114, self.bounds.size.width-80, 68);
    [updateLaterBtn addTarget:self action:@selector(updateLaterClick) forControlEvents:UIControlEventTouchUpInside];
    [contentView addSubview:updateLaterBtn];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)updateNowClick
{
    [self dismissAnimation];
    if (_updateAction) {
        _updateAction();
    }
}

- (void)updateLaterClick
{
    [self dismissAnimation];
}

#pragma mark - Network Requests


#pragma mark - Public Methods
+ (void)showWithData:(NSDictionary *)data update:(CRNewVersionViewUpdateAction)updateAction
{
    CRNewVersionView *view = [[CRNewVersionView alloc] initWithFrame:[UIScreen mainScreen].bounds data:data action:updateAction];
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
