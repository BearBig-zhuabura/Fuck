//
//  CRSingleDeviceView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/18.
//

#import "CRSingleDeviceView.h"
#import "CRCommonViews.h"
@interface CRSingleDeviceView()
@property(nonatomic, strong)UIImageView *dImgv;
@property(nonatomic, strong)UILabel *titleLabel;
@end

@implementation CRSingleDeviceView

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
    [self addSubview:self.dImgv];
    [self.dImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(246);
        make.left.right.top.equalTo(self);
    }];
    
    [self addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.dImgv.mas_bottom).offset(20);
        make.bottom.left.right.equalTo(self);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithText:(NSString *)text
{
    self.titleLabel.text = text;
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters

- (UIImageView*)dImgv
{
    if (!_dImgv) {
        _dImgv = [[UIImageView alloc] initWithImage:Image(@"robot1")];
    }
    return _dImgv;
}

- (UILabel*)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = [CRCommonViews createTitleLabelWithText:@"BluetaniX HydriX 2S" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

@end
