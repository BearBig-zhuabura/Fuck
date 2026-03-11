//
//  CRNoDeviceView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/29.
//

#import "CRNoMapView.h"
#import "CRCommonViews.h"
@interface CRNoMapView()
@property(nonatomic, strong)UIImageView *noMapImgv;
@property(nonatomic, strong)UILabel *tipLabel;
@end

@implementation CRNoMapView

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
    [self addSubview:self.noMapImgv];
    [self addSubview:self.tipLabel];
    
    [self.noMapImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self);
        make.top.equalTo(self);
        make.width.offset(200);
        make.height.offset(300);
    }];
    
    [self.tipLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.noMapImgv.mas_bottom).offset(20);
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
- (UIImageView*)noMapImgv
{
    if (!_noMapImgv) {
        _noMapImgv = [[UIImageView alloc] initWithImage:Image(@"no_map")];
    }
    return _noMapImgv;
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
