//
//  CRDeviceModeView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/20.
//

#import "CRDeviceModeView.h"
#import "CRCommonViews.h"
@interface CRDeviceModeView()
@property(nonatomic, strong)UIImageView *modeImgv;
@property(nonatomic, strong)UILabel *modeNameLabel;
@property(nonatomic, strong)UILabel *statesLabel;
@end

@implementation CRDeviceModeView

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
    self.backgroundColor = Color_Theme_131F27_4;
    self.layer.cornerRadius = 16.f;
    self.layer.masksToBounds = YES;
    [self addSubview:self.modeImgv];
    [self addSubview:self.modeNameLabel];
    [self addSubview: self.statesLabel];
    
    UIButton *changeBtn = [CRCommonViews createCircleBtnWithIcon:@"change_mode" bgColor:Color_Theme_CFE9EF radius:20.f];
    [self addSubview:changeBtn];
    
    [changeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(40);
        make.right.equalTo(self).offset(-20);
        make.centerY.equalTo(self);
    }];
    
    [self.modeImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(40);
        make.left.equalTo(self).offset(20);
        make.centerY.equalTo(self);
    }];
    
    [self.modeNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.modeImgv.mas_right).offset(20);
        make.right.equalTo(changeBtn.mas_left).offset(-10);
        make.top.equalTo(self).offset(24);
    }];
    
    [self.statesLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.modeNameLabel);
        make.top.equalTo(self.modeNameLabel.mas_bottom);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithData:(NSDictionary*)data
{
    self.modeImgv.image = Image(data[@"icon"]);
    self.modeNameLabel.text = data[@"title"];
    self.statesLabel.text = data[@"preTitle"];
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)modeImgv
{
    if (!_modeImgv) {
        _modeImgv = [[UIImageView alloc] initWithImage:Image(@"standard_mode")];
    }
    return _modeImgv;
}

- (UILabel*)modeNameLabel
{
    if (!_modeNameLabel) {
        _modeNameLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _modeNameLabel.text = @"Standard Mode";
        _modeNameLabel.textColor = Color_Theme_131F27;
        _modeNameLabel.font = PoppinsFontMedium(FontSize16);
    }
    return _modeNameLabel;
}

- (UILabel*)statesLabel
{
    if (!_statesLabel) {
        _statesLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _statesLabel.text = @"Normal";
        _statesLabel.textColor = Color_Theme_131F27;
        _statesLabel.font = PoppinsFontRegular(FontSize12);
    }
    return _statesLabel;
}

@end
