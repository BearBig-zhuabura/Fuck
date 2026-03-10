//
//  CRModeCardCCell.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/10.
//

#import "CRModeCardCCell.h"

@interface CRModeCardCCell()
@property (nonatomic, strong) UIImageView *iconImageView;
@property (nonatomic, strong) UIImageView *simplifiedIconView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *modeButton;
@property (nonatomic, assign) BOOL isSimplifiedMode;
@end

@implementation CRModeCardCCell

#pragma mark - Life Cycle
- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        [self layoutCustomViews];
        self.backgroundColor = Color_Clear;
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    UIView *cView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 140, 140)];
    
    cView.backgroundColor = Color_Red;
    cView.layer.cornerRadius = 16.0f;
    
    
    [self.contentView addSubview:cView];
//
//    // 简化模式图标
//    _simplifiedIconView = [[UIImageView alloc] init];
//    _simplifiedIconView.contentMode = UIViewContentModeScaleAspectFit;
//    _simplifiedIconView.hidden = YES;
//    [self addSubview:_simplifiedIconView];
//    
//    // 完整内容区域
//    _iconImageView = [[UIImageView alloc] init];
//    _iconImageView.contentMode = UIViewContentModeScaleAspectFit;
//    [self addSubview:_iconImageView];
//    
//    _titleLabel = [[UILabel alloc] init];
//    _titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
//    _titleLabel.textColor = [UIColor blackColor];
//    _titleLabel.textAlignment = NSTextAlignmentCenter;
//    [self addSubview:_titleLabel];
//    
//    // 单个清洁强度按钮
//    _modeButton = [UIButton buttonWithType:UIButtonTypeSystem];
//    _modeButton.layer.cornerRadius = 8.0f;
//    _modeButton.titleLabel.font = [UIFont systemFontOfSize:12];
//    [_modeButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
//    [_modeButton addTarget:self action:@selector(modeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
//    [self updateModeButtonUI];
//    [self addSubview:_modeButton];
//
//// 简化图标
//    [_simplifiedIconView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.center.equalTo(self);
//        make.width.height.equalTo(@30);
//    }];
//    
//    // 完整内容
//    [_iconImageView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.mas_top).offset(16);
//        make.centerX.equalTo(self);
//        make.width.height.equalTo(@30);
//    }];
//    
//    [_titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(_iconImageView.mas_bottom).offset(8);
//        make.centerX.equalTo(self);
//        make.leading.trailing.equalTo(self).inset(8);
//    }];
//    
//    [_modeButton mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.bottom.equalTo(self.mas_bottom).offset(-16);
//        make.leading.trailing.equalTo(self).inset(16);
//        make.height.equalTo(@30);
//    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)modeButtonTapped:(UIButton *)sender
{

}

#pragma mark - Network Requests


#pragma mark - Public Methods
+ (CGSize)cellSize
{
    return CGSizeMake(140, 140);
}

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath
{
    
}
#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters



@end
