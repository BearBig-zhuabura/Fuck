//
//  CROnDeviceView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/17.
//

#import "CRConnectTipView.h"
#import "CRCommonViews.h"
@interface CRConnectTipView()
{
    NSInteger _step;
}
@property(nonatomic, strong)UIView *tipv;
@property(nonatomic, strong)UIImageView *onImgv;
@property(nonatomic, strong)UIButton *nextBtn;
@end

@implementation CRConnectTipView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        _step = 1;
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    self.tipv = [[UIView alloc]initWithFrame:CGRectZero];
    self.tipv.backgroundColor = Color_White;
    [self addSubview:self.tipv];
    
    [self.tipv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).offset(40 + NavigationBar_H);
        make.width.offset(235);
        make.height.offset(134);
        make.centerX.equalTo(self.mas_centerX);
    }];
    
    [self addSubview:self.onImgv];
    self.onImgv.hidden = YES;
    [self.onImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).offset(40 + NavigationBar_H);
        make.width.offset(335);
        make.height.offset(200);
        make.centerX.equalTo(self.mas_centerX);
    }];
    
    [self addSubview:self.nextBtn];
    [self.nextBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self).offset(-34);
        make.left.right.equalTo(self).inset(20);
        make.height.offset(68);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)nextClick
{
    if (_step == 1) {
        _step = 2;
        self.tipv.hidden = YES;
        self.onImgv.hidden = NO;
        [self.nextBtn setTitle:@"next 2/2" forState:UIControlStateNormal];
    }else{
        if ([self.delegate respondsToSelector:@selector(crConnectTipViewDelegateWithStep:)]) {
            [self.delegate crConnectTipViewDelegateWithStep:_step];
        }
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithStep:(NSInteger)step
{
    _step = step;
    if (step == 1) {
        self.tipv.hidden = NO;
        self.onImgv.hidden = YES;
    }else{
        self.tipv.hidden = YES;
        self.onImgv.hidden = NO;
    }
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)onImgv
{
    if (!_onImgv) {
        _onImgv = [[UIImageView alloc] initWithImage:Image(@"on_device")];
    }
    return _onImgv;
}


- (UIButton*)nextBtn
{
    if (!_nextBtn) {
        _nextBtn = [CRCommonViews createOpButtonWithTitle:@"next 1/2" titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Theme_131F27];
        [_nextBtn addTarget:self action:@selector(nextClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _nextBtn;
}

@end
