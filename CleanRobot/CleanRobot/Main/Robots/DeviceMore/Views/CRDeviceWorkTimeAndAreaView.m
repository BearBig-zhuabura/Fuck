//
//  CRDeviceWorkTimeAndAreaView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/29.
//

#import "CRDeviceWorkTimeAndAreaView.h"
#import "CRCommonViews.h"
@interface CRDeviceWorkTimeAndAreaView()
{
    BOOL _isHiddenRight;
}
@property(nonatomic, strong)UILabel *timeLabel;
@property(nonatomic, strong)UILabel *areaLabel;
@end

@implementation CRDeviceWorkTimeAndAreaView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame bgColor:(UIColor*)bgColor isHiddenRight:(BOOL)isHiddenRight
{
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = bgColor;
        _isHiddenRight = isHiddenRight;
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    self.layer.cornerRadius = 16.f;
    self.layer.masksToBounds = YES;
    
    [self addSubview:self.timeLabel];
    [self addSubview:self.areaLabel];
    
    UILabel *totalTimeLabel = [CRCommonViews createDescLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"totalTime"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    UILabel *totalAreaLabel = [CRCommonViews createDescLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:@"totalArea"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    
    UIView *lineView = [[UIView alloc] initWithFrame:CGRectZero];
    lineView.backgroundColor = Color_Theme_131F27_4;
    
    UIImageView *rightArrowImgv = [[UIImageView alloc] initWithImage:Image(@"right_arrow")];
    
    [self addSubview:totalAreaLabel];
    [self addSubview:totalTimeLabel];
    [self addSubview:lineView];
    
    if (!_isHiddenRight) {
        [self addSubview:rightArrowImgv];
        [rightArrowImgv mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.offset(24);
            make.right.equalTo(self).offset(-16);
            make.centerY.equalTo(self);
        }];
    }
    
    
    [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(1);
        make.height.offset(45);
        make.centerX.centerY.equalTo(self);
    }];
    
    
    
    [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(16);
        make.top.equalTo(self).offset(8);
        make.right.equalTo(lineView.mas_left).offset(-8);
    }];
    
    [totalTimeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.timeLabel);
        make.top.equalTo(self.timeLabel.mas_bottom).offset(8);
        make.bottom.equalTo(self).offset(-18);
    }];
    
    [self.areaLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(lineView.mas_right).offset(16);
        make.top.equalTo(self).offset(8);
        make.right.equalTo(self).offset(-40);
    }];
    
    [totalAreaLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.areaLabel);
        make.top.equalTo(self.areaLabel.mas_bottom).offset(8);
        make.bottom.equalTo(self).offset(-18);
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
- (UILabel*)timeLabel
{
    if (!_timeLabel) {
        _timeLabel = [CRCommonViews createLabelWithVal1:@"80" val2:@"40" val1Unit:@" h " val2Unit:@" mins" textColor:Color_Theme_131F27 unitColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize28) unitFont:PoppinsFontMedium(FontSize12)];
    }
    return _timeLabel;
}

- (UILabel*)areaLabel
{
    if (!_areaLabel) {
        _areaLabel = [CRCommonViews createLabelWithVal:@"400" valUnit:@" ft²" textColor:Color_Theme_131F27 unitColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize28) unitFont:PoppinsFontMedium(FontSize12)];
    }
    return _areaLabel;
}


@end
