//
//  CRNoIconItemCellView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/27.
//

#import "CRNoIconItemCellView.h"
#import "CRCommonViews.h"
@interface CRNoIconItemCellView()
{
    BOOL _isShowLine;
}
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subTitleLabel;
@property (nonatomic, strong) UIImageView *rightArrowImgv;
@end

@implementation CRNoIconItemCellView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame isShowLine:(BOOL)isShowLine
{
    if (self = [super initWithFrame:frame]) {
        _isShowLine = isShowLine;
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    [self addSubview:self.titleLabel];
    [self addSubview:self.subTitleLabel];
    [self addSubview:self.rightArrowImgv];
    
    [self.rightArrowImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.right.equalTo(self).offset(-16);
        make.centerY.equalTo(self);
    }];
    
    [self.subTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.rightArrowImgv.mas_left).offset(-5);
        make.centerY.equalTo(self);
    }];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(16);
        make.right.equalTo(self.subTitleLabel.mas_left).offset(12);
        make.centerY.equalTo(self);
    }];
    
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
- (void)configViewWithTitle:(NSString *)title subTitle:(NSString *)subTitle
{
    self.titleLabel.text = title;
    self.subTitleLabel.text = subTitle;
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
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
        _subTitleLabel.textAlignment = NSTextAlignmentRight;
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
