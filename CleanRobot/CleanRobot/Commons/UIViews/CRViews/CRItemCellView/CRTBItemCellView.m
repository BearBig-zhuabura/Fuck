//
//  CRTBItemCellView.m
//  CleanRobot
//
//  Created by YJKJ on 2026/2/9.
//

#import "CRTBItemCellView.h"
#import "CRCommonViews.h"
@interface CRTBItemCellView()
{
    BOOL _isShowLine;
    BOOL _isShowSubTitle;
}
@property (nonatomic, strong) UIImageView *iconImgv;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subTitleLabel;
@property (nonatomic, strong) UIImageView *rightArrowImgv;
@end

@implementation CRTBItemCellView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame isShowLine:(BOOL)isShowLine isShowSubTitle:(BOOL)isShowSubTitle
{
    if (self = [super initWithFrame:frame]) {
        _isShowLine = isShowLine;
        _isShowSubTitle = isShowSubTitle;
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    [self addSubview:self.iconImgv];
    [self addSubview:self.titleLabel];
    
    if (_isShowSubTitle) {
        [self addSubview:self.subTitleLabel];
    }
    
    [self addSubview:self.rightArrowImgv];
    
    [self.iconImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(48);
        make.left.equalTo(self).offset(16);
        make.centerY.equalTo(self);
    }];
    
    [self.rightArrowImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.right.equalTo(self).offset(-16);
        make.centerY.equalTo(self);
    }];
    
    if (_isShowSubTitle) {
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.iconImgv.mas_right).offset(16);
            make.right.equalTo(self.rightArrowImgv.mas_left).offset(-12);
            make.top.equalTo(self).offset(20);
        }];
        [self.subTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(self.titleLabel);
            make.top.equalTo(self.titleLabel.mas_bottom).offset(8);
        }];
    }else{
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.iconImgv.mas_right).offset(16);
            make.right.equalTo(self.rightArrowImgv.mas_left).offset(-12);
            make.centerY.equalTo(self);
        }];
    }
    
    if (_isShowLine) {
        UIView *lineView = [CRCommonViews createLineViewWithBgColor:Color_Theme_131F27_4];
        [self addSubview:lineView];
        
        [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self).offset(-1);
            make.left.right.equalTo(self).inset(16);
            make.height.offset(1);
        }];
    }
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithTitle:(NSString *)title icon:(NSString*)icon subTitle:(NSString *)subTitle
{
    self.titleLabel.text = title;
    self.iconImgv.image = Image(icon);
    if (_isShowSubTitle) {
        self.subTitleLabel.text = subTitle;
    }
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)iconImgv
{
    if (!_iconImgv) {
        _iconImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
    }
    return _iconImgv;
}

- (UILabel*)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _titleLabel.textColor = Color_Theme_131F27;
        _titleLabel.font = PoppinsFontMedium(FontSize16);
    }
    return _titleLabel;
}

- (UILabel*)subTitleLabel
{
    if (!_subTitleLabel) {
        _subTitleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _subTitleLabel.textColor = Color_Theme_131F27_40;
        _subTitleLabel.font = PoppinsFontRegular(FontSize14);
        _subTitleLabel.numberOfLines = 0;
    }
    return _subTitleLabel;
}

- (UIImageView*)rightArrowImgv
{
    if (!_rightArrowImgv) {
        _rightArrowImgv = [[UIImageView alloc] initWithImage:Image(@"right_arrow")];
    }
    return _rightArrowImgv;
}



@end
