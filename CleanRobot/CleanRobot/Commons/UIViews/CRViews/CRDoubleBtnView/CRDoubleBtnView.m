//
//  CRDoubleBtnView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/18.
//

#import "CRDoubleBtnView.h"
#import "CRCommonViews.h"
@interface CRDoubleBtnView()
@property(nonatomic, strong)UIButton *btn1;
@property(nonatomic, strong)UIButton *btn2;
@end

@implementation CRDoubleBtnView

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
    [self addSubview:self.btn1];
    [self.btn1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.equalTo(self);
        make.width.offset((Screen_W - 48)/2);
    }];
    [self addSubview:self.btn2];
    [self.btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.top.bottom.equalTo(self);
        make.width.offset((Screen_W - 48)/2);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)btnClick:(UIButton*)sender
{
    if ([self.delegate respondsToSelector:@selector(crDoubleBtnViewDelegateClick:)]) {
        [self.delegate crDoubleBtnViewDelegateClick:sender.tag];
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithTitle1:(NSString*)title1 title2:(NSString*)title2
{
    
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIButton*)btn1
{
    if (!_btn1) {
        _btn1 = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"cancel"] titleColor:Color_Theme_131F27_40 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Clear radius:34.f borderWidth:1.f borderColor:Color_Theme_131F27_10];
        _btn1.tag = 0;
        [_btn1 addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _btn1;
}

- (UIButton*)btn2
{
    if (!_btn2) {
        _btn2 = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager]localizedStringForKey:@"connect"] titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Theme_131F27];
        _btn2.tag = 1;
        [_btn2 addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _btn2;
}

@end
