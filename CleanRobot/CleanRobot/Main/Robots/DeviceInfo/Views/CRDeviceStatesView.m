//
//  CRDeviceStatesView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/20.
//

#import "CRDeviceStatesView.h"
#import "CRCommonViews.h"

@interface CRDeviceStatesView()
@property(nonatomic, strong)UILabel *powerLabel;
@property(nonatomic, strong)UILabel *statesLabel;
@end

@implementation CRDeviceStatesView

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
    UIView *sView = [[UIView alloc] initWithFrame:CGRectZero];
    [self addSubview:sView];
    [sView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(self);
//        make.width.offset(105);
        make.height.offset(45);
    }];
    
    UILabel *label = [CRCommonViews createDescLabelWithText:@"%" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    [sView addSubview:label];
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(12);
        make.right.bottom.equalTo(sView);
    }];
    UIImageView *pImgV =  [[UIImageView alloc] initWithFrame:CGRectZero];
    pImgV.image = [UIImage imageNamed:@"power"];
    [sView addSubview:pImgV];
    [pImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.left.bottom.equalTo(sView);
    }];
    
    [sView addSubview:self.powerLabel];
    [self.powerLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(35);
        make.bottom.equalTo(sView);
        make.left.equalTo(pImgV.mas_right).offset(2);
        make.right.equalTo(label.mas_left).offset(-2);
    }];
    [self addSubview:self.statesLabel];
    [self.statesLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.bottom.equalTo(self);
        make.top.equalTo(sView.mas_bottom).offset(8);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithData:(NSDictionary*)data
{
    NSDictionary *batteryInfo = data[@"battery_info"];
    NSNumber *battery_value_percent = batteryInfo[@"battery_value_percent"];
    self.powerLabel.text = [NSString stringWithFormat:@"%@",battery_value_percent];
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UILabel*)statesLabel
{
    if (!_statesLabel) {
        _statesLabel = [CRCommonViews createTitleLabelWithText:@"· Offline" textColor:Color_Theme_131F27_40 textFont:PoppinsFontMedium(FontSize14)];
    }
    return _statesLabel;
}

- (UILabel*)powerLabel
{
    if (!_powerLabel) {
        _powerLabel = [CRCommonViews createTitleLabelWithText:@"0" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize44)];
        _powerLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _powerLabel;
}

@end
