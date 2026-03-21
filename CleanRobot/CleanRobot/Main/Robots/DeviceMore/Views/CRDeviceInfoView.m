//
//  CRDeviceInfoView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/29.
//

#import "CRDeviceInfoView.h"
#import "CRCommonViews.h"
#import "CRDeviceModel.h"
@interface CRDeviceInfoView()
@property (nonatomic, strong) UIImageView *deviceImgv;
@property (nonatomic, strong) UILabel *nameLabel;
@property (nonatomic, strong) UILabel *versionLabel;
@end

@implementation CRDeviceInfoView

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
    [self addSubview:self.deviceImgv];
    [self addSubview:self.nameLabel];
    [self addSubview:self.versionLabel];
    UIImage *editImg = [UIImage imageWithOriginalImage:Image(@"edit") tintColor:Color_Theme_131F27_40];
    UIButton *editBtn = [[UIButton alloc] initWithFrame:CGRectZero];
    [editBtn setImage:editImg forState:UIControlStateNormal];
    [editBtn addTarget:self action:@selector(editClick) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:editBtn];
    
    [editBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.right.equalTo(self).offset(-20);
        make.centerY.equalTo(self);
    }];
    
    [self.deviceImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(64);
        make.left.equalTo(self).offset(20);
        make.centerY.equalTo(self);
    }];
    
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.deviceImgv.mas_right).offset(12);
        make.right.equalTo(editBtn.mas_left).offset(12);
        make.top.equalTo(self).offset(8);
    }];
    
    [self.versionLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.nameLabel);
        make.top.equalTo(self.nameLabel.mas_bottom).offset(8);
        make.bottom.equalTo(self).offset(-8);
    }];
    
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)editClick
{
    if ([self.delegate respondsToSelector:@selector(crDeviceInfoViewDelegateEditClick)]) {
        [self.delegate crDeviceInfoViewDelegateEditClick];
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithModel:(CRDeviceModel *)model
{
    self.nameLabel.text = model.deviceName;
    self.versionLabel.text = [NSString stringWithFormat:@"%@%@",[[WPLanguageUtil sharedManager] localizedStringForKey:@"firmwareVersion"], model.hardwareVersion];
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)deviceImgv
{
    if (!_deviceImgv) {
        _deviceImgv = [[UIImageView alloc] initWithImage:Image(@"robot1")];
    }
    return _deviceImgv;
}

- (UILabel*)nameLabel
{
    if (!_nameLabel) {
        _nameLabel = [CRCommonViews createTitleLabelWithText:@"Product Name" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize20)];
    }
    return _nameLabel;
}

- (UILabel*)versionLabel
{
    if (!_versionLabel) {
        _versionLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager] localizedStringForKey:@"firmwareVersion"] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize14)];
    }
    return _versionLabel;
}


@end
