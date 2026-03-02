//
//  CRSearchDeviceView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/17.
//

#import "CRSearchDeviceView.h"
#import "CRCommonViews.h"
@interface CRSearchDeviceView()
@property(nonatomic, strong)UIImageView *animationImgV;
@property(nonatomic, strong)UILabel *titleLabel;
@property(nonatomic, strong)UILabel *descLabel;
@property(nonatomic, strong)UIButton *tryAgainBtn;
@end

@implementation CRSearchDeviceView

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
    [self addSubview:self.animationImgV];
    [self.animationImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(375);
        make.height.offset(300);
        make.top.equalTo(self).offset(40);
        make.centerX.equalTo(self.mas_centerX);
    }];
    
    [self addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.animationImgV.mas_bottom);
        make.width.offset(220);
        make.centerX.equalTo(self.mas_centerX);
    }];
    
    [self addSubview:self.descLabel];
    [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(20);
        make.width.offset(240);
        make.centerX.equalTo(self.mas_centerX);
    }];
    
    [self addSubview:self.tryAgainBtn];
    [self.tryAgainBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(68);
        make.left.right.equalTo(self).inset(20);
        make.bottom.equalTo(self);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)tryAgainClick
{
    self.animationImgV.image = Image(@"bluetooth_search");
    if ([self.delegate respondsToSelector:@selector(crSearchDeviceViewDelegateWithTryAgainClick)]) {
        [self.delegate crSearchDeviceViewDelegateWithTryAgainClick];
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithText:(NSString *)title desc:(NSString *)desc isHiddenBtn:(BOOL)isHiddenBtn
{
    self.titleLabel.text = title;
    self.descLabel.text = desc;
    self.tryAgainBtn.hidden = isHiddenBtn;
    if (!isHiddenBtn) {
        self.animationImgV.image = Image(@"bluetooth_search_fail");
    }
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters

- (UIImageView*)animationImgV
{
    if (!_animationImgV) {
        _animationImgV = [[UIImageView alloc] initWithFrame:CGRectZero];
        _animationImgV.image = Image(@"bluetooth_search");
    }
    return _animationImgV;
}

- (UILabel*)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"searching"] textColor:Color_Theme_EB813B textFont:PoppinsFontRegular(FontSize16)];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

- (UILabel*)descLabel
{
    if (!_descLabel) {
        _descLabel = [CRCommonViews createDescLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"searchingDesc"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize14)];
        _descLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _descLabel;
}

- (UIButton*)tryAgainBtn
{
    if (!_tryAgainBtn) {
        _tryAgainBtn = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"tryAgain"] titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Theme_131F27];
        [_tryAgainBtn addTarget:self action:@selector(tryAgainClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _tryAgainBtn;
}

@end
