//
//  CRItemCellView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import "CRItemCellView.h"
#import "CRCommonViews.h"
@interface CRItemCellView()
{
    BOOL _isShowLine;
}
@property (nonatomic, strong) UIImageView *iconImgv;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIImageView *rightArrowImgv;
@end

@implementation CRItemCellView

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
    [self addSubview:self.iconImgv];
    [self addSubview:self.titleLabel];
    [self addSubview:self.rightArrowImgv];
    
    [self.iconImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.left.equalTo(self).offset(16);
        make.centerY.equalTo(self);
    }];
    
    [self.rightArrowImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.right.equalTo(self).offset(-16);
        make.centerY.equalTo(self);
    }];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconImgv.mas_right).offset(12);
        make.right.equalTo(self.rightArrowImgv.mas_left).offset(12);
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
- (void)configViewWithTitle:(NSString*)title icon:(NSString*)icon isGraying:(BOOL)isGraying
{
    self.titleLabel.text = [[WPLanguageUtil sharedManager] localizedStringForKey:title];
    self.iconImgv.image = Image(icon);
    [self setViewEnabled:!isGraying];
}

#pragma mark - Private Methods
#pragma mark - 设置禁用/启用状态  灰度化
- (void)setViewEnabled:(BOOL)enabled
{
    if (enabled) {
        // 启用状态：移除滤镜，恢复正常显示
        self.layer.sublayers = [self.layer.sublayers filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id  _Nullable obj, NSDictionary<NSString *,id> * _Nullable bindings) {
            return ![obj isKindOfClass:[CIFilter class]];
        }]];
        self.alpha = 1.0;
    } else {
        // 禁用状态：添加灰度滤镜
        CIFilter *grayFilter = [CIFilter filterWithName:@"CIPhotoEffectMono"];
        CALayer *filterLayer = [CALayer layer];
        filterLayer.frame = self.bounds;
        filterLayer.filters = @[grayFilter];
        [self.layer addSublayer:filterLayer];
        // 可选：稍微降低透明度，增强禁用视觉效果
        self.alpha = 0.3;
    }
    self.userInteractionEnabled = enabled;
}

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

- (UIImageView*)rightArrowImgv
{
    if (!_rightArrowImgv) {
        _rightArrowImgv = [[UIImageView alloc] initWithImage:Image(@"right_arrow")];
    }
    return _rightArrowImgv;
}




@end
