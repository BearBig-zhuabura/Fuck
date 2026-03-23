//
//  CRConnectDeviceView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/4.
//

#import "CRConnectDeviceView.h"
#import "CRCommonViews.h"
@interface CRConnectDeviceView()
{
    BOOL _isConnectSuccess;
}
@property(nonatomic, strong)UIImageView *animationImgV;
@property(nonatomic, strong)UILabel *titleLabel;
@property(nonatomic, strong)UILabel *descLabel;
@property(nonatomic, strong)UIButton *opBtn;
@end

@implementation CRConnectDeviceView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        _isConnectSuccess = NO;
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
    
    [self addSubview:self.opBtn];
    [self.opBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(68);
        make.left.right.equalTo(self).inset(20);
        make.bottom.equalTo(self);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)opClick
{
    if (_isConnectSuccess) {
        if ([self.delegate respondsToSelector:@selector(crConnectDeviceViewDelegateWithStartClick)]) {
            [self.delegate crConnectDeviceViewDelegateWithStartClick];
        }
    }else{
        self.animationImgV.image = Image(@"wifi_connect");
        if ([self.delegate respondsToSelector:@selector(crConnectDeviceViewDelegateWithTryAgainClick)]) {
            [self.delegate crConnectDeviceViewDelegateWithTryAgainClick];
        }
    }
}


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithText:(NSString *)title desc:(NSString *)desc isConnectSuccess:(BOOL)isConnectSuccess isHiddenBtn:(BOOL)isHiddenBtn
{
    _isConnectSuccess = isConnectSuccess;
    self.opBtn.hidden = isHiddenBtn;
    self.descLabel.text = desc;
    self.titleLabel.text = title;
    if (isConnectSuccess) {
        self.titleLabel.textColor = Color_Theme_131F27;
        self.titleLabel.font = PoppinsFontMedium(FontSize40);
        [self.opBtn setTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"start"] forState:UIControlStateNormal];
    }else{
        self.animationImgV.image = Image(@"wifi_connect_fail");
        self.titleLabel.textColor = Color_Theme_FF4433;
        self.titleLabel.font = PoppinsFontRegular(FontSize16);
        [self.opBtn setTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"tryAgain"] forState:UIControlStateNormal];
    }
    
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)animationImgV
{
    if (!_animationImgV) {
        _animationImgV = [[UIImageView alloc] initWithFrame:CGRectZero];
        _animationImgV.image = Image(@"wifi_connect");
    }
    return _animationImgV;
}


- (UILabel*)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = [CRCommonViews createTitleLabelWithText:@"0%" textColor:Color_Theme_FF4433 textFont:PoppinsFontRegular(FontSize16)];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

- (UILabel*)descLabel
{
    if (!_descLabel) {
        _descLabel = [CRCommonViews createDescLabelWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"connectingToDevice"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize14)];
        _descLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _descLabel;
}

- (UIButton*)opBtn
{
    if (!_opBtn) {
        _opBtn = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"tryAgain"] titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Theme_131F27];
        [_opBtn addTarget:self action:@selector(opClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _opBtn;
}


@end
