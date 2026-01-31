//
//  CRNoDeviceView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/29.
//

#import "CRNoDeviceView.h"
#import "CRCommonViews.h"
@interface CRNoDeviceView()
@property(nonatomic, strong)UIImageView *noDeviceImgv;
@property(nonatomic, strong)UILabel *tipLabel;
@end

@implementation CRNoDeviceView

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
    [self addSubview:self.noDeviceImgv];
    [self addSubview:self.tipLabel];
    
    [self.noDeviceImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self);
        make.top.equalTo(self);
        make.width.offset(200);
        make.height.offset(300);
    }];
    
    [self.tipLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.noDeviceImgv.mas_bottom).offset(20);
        make.left.right.equalTo(self).inset(64);
        make.bottom.equalTo(self);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configView
{
    
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)noDeviceImgv
{
    if (!_noDeviceImgv) {
        _noDeviceImgv = [[UIImageView alloc] initWithImage:Image(@"no_device")];
    }
    return _noDeviceImgv;
}

- (UILabel*)tipLabel
{
    if (!_tipLabel) {
        _tipLabel = [CRCommonViews createDescLabelWithText:@"The device automatically scans the map when activated" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
        _tipLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _tipLabel;
}

@end
