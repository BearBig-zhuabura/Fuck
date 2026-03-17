//
//  CRDevicesEmptyView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/5.
//

#import "CRDevicesEmptyView.h"
#import "CRCommonViews.h"
@interface CRDevicesEmptyView()
@property(nonatomic, strong)UIView *scenceView;
@property(nonatomic, strong)UIButton *addBtn;
@end

@implementation CRDevicesEmptyView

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
    [self addSubview:self.scenceView];
    [self addSubview:self.addBtn];
    
    [self.scenceView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(270);
        make.top.equalTo(self);
        make.centerX.equalTo(self);
    }];
    
    [self.addBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(72);
        make.width.offset(220);
        make.top.equalTo(self.scenceView.mas_bottom).offset(40);
        make.bottom.equalTo(self);
        make.centerX.equalTo(self);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)addClick
{
    if ([self.delegate respondsToSelector:@selector(crDevicesEmptyViewDelegateAddClick)]) {
        [self.delegate crDevicesEmptyViewDelegateAddClick];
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
- (UIView*)scenceView
{
    if (!_scenceView) {
        _scenceView = [CRCommonViews createCircleViewWithBgColor:Color_White radius:16.f];
    }
    return _scenceView;
}

- (UIButton*)addBtn
{
    if (!_addBtn) {
        _addBtn = [CRCommonViews createOpButtonWithTitle:@"Add Product" titleColor:Color_Theme_131F27 titleFont:PoppinsFontMedium(FontSize20) bgColor:Color_White radius:36.f borderWidth:0 borderColor:Color_Clear];
        [_addBtn setImage:Image(@"plus") forState:UIControlStateNormal];
        [_addBtn addTarget:self action:@selector(addClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _addBtn;
}

@end
