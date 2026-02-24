//
//  CRModeCardView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/24.
//

#import "CRModeCardView.h"

@interface CRModeCardView()
@property (nonatomic, strong) UIImageView *iconImageView;
@property (nonatomic, strong) UIImageView *simplifiedIconView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *modeButton;
@property (nonatomic, assign) WPCleanModeType currentMode;
@property (nonatomic, assign) BOOL isSimplifiedMode;
@end

@implementation CRModeCardView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        [self layoutCustomViews];
        self.currentMode = WPCleanModeTypeNormal;
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    self.backgroundColor = [UIColor whiteColor];
    self.layer.cornerRadius = 16.0f;
    self.layer.shadowRadius = 8.0f;
    self.layer.shadowOpacity = 0.2f;
    self.layer.shadowOffset = CGSizeMake(0, 4);
    self.layer.shadowColor = [UIColor lightGrayColor].CGColor;
    
    // 简化模式图标
    _simplifiedIconView = [[UIImageView alloc] init];
    _simplifiedIconView.contentMode = UIViewContentModeScaleAspectFit;
    _simplifiedIconView.hidden = YES;
    [self addSubview:_simplifiedIconView];
    
    // 完整内容区域
    _iconImageView = [[UIImageView alloc] init];
    _iconImageView.contentMode = UIViewContentModeScaleAspectFit;
    [self addSubview:_iconImageView];
    
    _titleLabel = [[UILabel alloc] init];
    _titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    _titleLabel.textColor = [UIColor blackColor];
    _titleLabel.textAlignment = NSTextAlignmentCenter;
    [self addSubview:_titleLabel];
    
    // 单个清洁强度按钮
    _modeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    _modeButton.layer.cornerRadius = 8.0f;
    _modeButton.titleLabel.font = [UIFont systemFontOfSize:12];
    [_modeButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [_modeButton addTarget:self action:@selector(modeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self updateModeButtonUI];
    [self addSubview:_modeButton];

// 简化图标
    [_simplifiedIconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self);
        make.width.height.equalTo(@30);
    }];
    
    // 完整内容
    [_iconImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mas_top).offset(16);
        make.centerX.equalTo(self);
        make.width.height.equalTo(@30);
    }];
    
    [_titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(_iconImageView.mas_bottom).offset(8);
        make.centerX.equalTo(self);
        make.leading.trailing.equalTo(self).inset(8);
    }];
    
    [_modeButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.mas_bottom).offset(-16);
        make.leading.trailing.equalTo(self).inset(16);
        make.height.equalTo(@30);
    }];
}

- (void)updateModeButtonUI {
    NSString *title;
    UIColor *color;
    
    switch (self.currentMode) {
        case WPCleanModeTypeNormal:
            title = @"NORMAL";
            color = [UIColor lightGrayColor];
            break;
        case WPCleanModeTypeEco:
            title = @"ECO";
            color = [UIColor systemGreenColor];
            break;
        case WPCleanModeTypeDeep:
            title = @"DEEP";
            color = [UIColor systemOrangeColor];
            break;
    }
    
    [_modeButton setTitle:title forState:UIControlStateNormal];
    _modeButton.backgroundColor = color;
    self.layer.shadowColor = color.CGColor;
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)modeButtonTapped:(UIButton *)sender
{
    // 循环切换模式
    WPCleanModeType nextMode = (self.currentMode + 1) % 3;
    [self setCurrentMode:nextMode animated:YES];
    
    if (self.modeChangedBlock) {
        self.modeChangedBlock(nextMode);
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configureWithData:(NSDictionary *)mode
{
    self.titleLabel.text = mode[@"title"];
    self.iconImageView.image = Image(mode[@"icon"]);
    self.simplifiedIconView.image = Image(mode[@"icon"]);
}


- (void)setCurrentMode:(WPCleanModeType)currentMode animated:(BOOL)animated
{
    _currentMode = currentMode;
        
    if (animated) {
        [UIView animateWithDuration:0.3 animations:^{
            [self updateModeButtonUI];
        }];
    } else {
        [self updateModeButtonUI];
    }
}

- (void)updateSizeWithScale:(CGFloat)scale
{
    // 基准尺寸140，根据scale计算当前尺寸
    CGFloat targetWidth = 140 * scale;
    CGFloat targetHeight = 140 * scale;
    
    // 修复：避免尺寸为0或负数
    targetWidth = MAX(targetWidth, 1);
    targetHeight = MAX(targetHeight, 1);
    
    // 更新frame（使用bounds避免位置偏移）
    self.bounds = CGRectMake(0, 0, targetWidth, targetHeight);
    self.layer.cornerRadius = 16 * scale;
    
    // 切换简化/完整模式
    BOOL shouldSimplify = scale < 0.8;
    if (shouldSimplify != self.isSimplifiedMode) {
        self.isSimplifiedMode = shouldSimplify;
        self.simplifiedIconView.hidden = !shouldSimplify;
        self.iconImageView.hidden = shouldSimplify;
        self.titleLabel.hidden = shouldSimplify;
        self.modeButton.hidden = shouldSimplify;
    }
    
    // 更新阴影强度
    self.layer.shadowOpacity = shouldSimplify ? 0.1 : 0.2;
}


#pragma mark - Private Methods
- (UIButton *)createModeButtonWithTitle:(NSString *)title color:(UIColor *)color tag:(NSInteger)tag {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    [button setTitle:title forState:UIControlStateNormal];
    [button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    button.backgroundColor = color;
    button.layer.cornerRadius = 8.0f;
    button.tag = tag;
    [button addTarget:self action:@selector(modeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    return button;
}

#pragma mark - Setters


#pragma mark - Getters



@end
