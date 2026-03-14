//
//  CRModeCardCCell.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/10.
//

#import "CRModeCardCCell.h"

@interface CRModeCardCCell()
{
    NSInteger _cleanModeValue;
    NSInteger _cleanModeSIndex;
    NSArray *_cleanModes;
}
@property (nonatomic, strong) UIView *sView;
@property (nonatomic, strong) UIImageView *simplifiedIconImgV;
@property (nonatomic, strong) UIView *cView;
@property (nonatomic, strong) UIImageView *iconImgV;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *modeBtn;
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
    [self.contentView addSubview:self.sView];
    [self.sView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    
    [self.sView addSubview:self.simplifiedIconImgV];
    [self.simplifiedIconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(60);
        make.centerX.centerY.equalTo(self.sView);
    }];
    
    [self.contentView addSubview:self.cView];
    [self.cView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    
    
    
    [self.cView addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.cView).inset(20);
        make.centerX.centerY.equalTo(self.cView);
    }];
    
    [self.cView addSubview:self.iconImgV];
    [self.iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(40);
        make.centerX.equalTo(self.cView);
        make.bottom.equalTo(self.titleLabel.mas_top).offset(-4);
    }];
    
    [self.cView addSubview:self.modeBtn];
    [self.modeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.cView).inset(20);
        make.top.equalTo(self.titleLabel.mas_bottom).offset(4);
        make.height.offset(30);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)modeButtonClick:(UIButton *)sender
{
    if (_cleanModeSIndex == 0) {
        _cleanModeSIndex = 1;
        [self.modeBtn setBackgroundColor:Color_Theme_CFE9EF];
        [self setCustomView:self.cView shadowColor:Color_Theme_CFE9EF];
    }else if(_cleanModeSIndex == 1) {
        _cleanModeSIndex = 2;
        [self.modeBtn setBackgroundColor:Color_Theme_F6C7A7];
        [self setCustomView:self.cView shadowColor:Color_Theme_F6C7A7];
    }else if(_cleanModeSIndex == 2) {
        _cleanModeSIndex = 0;
        [self.modeBtn setBackgroundColor:Color_Theme_CDE3A6];
        [self setCustomView:self.cView shadowColor:Color_Theme_CDE3A6];
    }
    
    NSDictionary *cleanMode = _cleanModes[_cleanModeSIndex];
    _cleanModeValue = [cleanMode[@"value"] integerValue];
    [self.modeBtn setTitle:cleanMode[@"title"] forState:UIControlStateNormal];
    
    if ([self.delegate respondsToSelector:@selector(CRModeCardCCellDelegateChangeCleanModeValue:)]) {
        [self.delegate CRModeCardCCellDelegateChangeCleanModeValue:_cleanModeValue];
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
+ (CGSize)cellSize
{
    return CGSizeMake(Fit_Screen_W(160), Fit_Screen_W(160));
}

- (void)configCellWithData:(NSDictionary*)data isSimplified:(BOOL)isSimplified indexPath:(NSIndexPath*)indexPath
{
    self.cView.hidden = !isSimplified;
    self.sView.hidden = isSimplified;
    
    self.simplifiedIconImgV.image = Image(data[@"icon"]);
    self.iconImgV.image = Image(data[@"icon"]);
    
    
    NSString *title = data[@"title"];
    NSString *newTitle= [title stringByReplacingOccurrencesOfString:@" " withString:@"\n"];
    NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:newTitle];
    self.titleLabel.attributedText = attrStr;
    
    
    _cleanModeSIndex = [data[@"preSelectedIdx"] integerValue];
    _cleanModes = data[@"preferences"];
    NSDictionary *cleanMode = _cleanModes[_cleanModeSIndex];
    _cleanModeValue = [cleanMode[@"value"] integerValue];
    [self.modeBtn setTitle:cleanMode[@"title"] forState:UIControlStateNormal];
    
    if (!isSimplified) {
        UIColor *bgColor = nil;
        if (_cleanModeSIndex == 0) {
            bgColor = Color_Theme_CDE3A6;
        } else if (_cleanModeSIndex == 1) {
            bgColor = Color_Theme_CFE9EF;
        } else if (_cleanModeSIndex == 2) {
            bgColor = Color_Theme_F6C7A7;
        }
        [self.modeBtn setBackgroundColor:bgColor];
        [self setCustomView:self.cView shadowColor:bgColor];
    }
}
#pragma mark - Private Methods
///设置 view 的阴影
- (void)setCustomView:(UIView*)view shadowColor:(UIColor*)color
{
    view.layer.cornerRadius = 16.f;
    view.layer.shadowColor = color.CGColor;
    view.layer.shadowRadius = 12;
    view.layer.shadowOpacity = 0.8;
    view.layer.shadowOffset = CGSizeMake(0, 0);
    
    // 添加多层阴影实现发散效果
//    [self addMultiLayerShadowToView:view withColor:color];
}

/// 添加多层阴影实现四面发散效果
- (void)addMultiLayerShadowToView:(UIView*)view withColor:(UIColor*)color
{
    // 移除旧的阴影层
    [[view.layer.sublayers copy] enumerateObjectsUsingBlock:^(CALayer *layer, NSUInteger idx, BOOL *stop) {
        if ([layer.name isEqualToString:@"shadowLayer1"] || [layer.name isEqualToString:@"shadowLayer2"]) {
            [layer removeFromSuperlayer];
        }
    }];
    
    // 第一层阴影：较大范围，较低不透明度
    CAShapeLayer *shadowLayer1 = [CAShapeLayer layer];
    shadowLayer1.name = @"shadowLayer1";
    shadowLayer1.frame = CGRectMake(-30, -30, view.bounds.size.width + 60, view.bounds.size.height + 60);
    shadowLayer1.fillColor = [UIColor clearColor].CGColor;
    UIBezierPath *path1 = [UIBezierPath bezierPathWithRoundedRect:shadowLayer1.bounds cornerRadius:16];
    shadowLayer1.path = path1.CGPath;
    shadowLayer1.shadowColor = color.CGColor;
    shadowLayer1.shadowRadius = 30;
    shadowLayer1.shadowOpacity = 0.2;
    shadowLayer1.shadowOffset = CGSizeMake(0, 0);
    shadowLayer1.zPosition = -1;
    [view.layer addSublayer:shadowLayer1];
    
    // 第二层阴影：中等范围，中等不透明度
    CAShapeLayer *shadowLayer2 = [CAShapeLayer layer];
    shadowLayer2.name = @"shadowLayer2";
    shadowLayer2.frame = CGRectMake(-15, -15, view.bounds.size.width + 30, view.bounds.size.height + 30);
    shadowLayer2.fillColor = [UIColor clearColor].CGColor;
    UIBezierPath *path2 = [UIBezierPath bezierPathWithRoundedRect:shadowLayer2.bounds cornerRadius:16];
    shadowLayer2.path = path2.CGPath;
    shadowLayer2.shadowColor = color.CGColor;
    shadowLayer2.shadowRadius = 20;
    shadowLayer2.shadowOpacity = 0.4;
    shadowLayer2.shadowOffset = CGSizeMake(0, 0);
    shadowLayer2.zPosition = -1;
    [view.layer addSublayer:shadowLayer2];
}


#pragma mark - Setters


#pragma mark - Getters
- (UIView*)sView
{
    if (!_sView) {
        _sView = [[UIView alloc] initWithFrame:CGRectZero];
        _sView.backgroundColor = Color_White;
        [self setCustomView:_sView shadowColor:Color_Theme_131F27_40];
    }
    return _sView;
}

- (UIImageView*)simplifiedIconImgV
{
    if (!_simplifiedIconImgV) {
        _simplifiedIconImgV = [[UIImageView alloc] initWithFrame:CGRectZero];
    }
    return _simplifiedIconImgV;
}

- (UIView*)cView
{
    if (!_cView) {
        _cView = [[UIView alloc] initWithFrame:CGRectZero];
        _cView.backgroundColor = Color_White;
        [self setCustomView:_cView shadowColor:Color_Theme_CFE9EF];
    }
    return _cView;
}

- (UIImageView*)iconImgV
{
    if (!_iconImgV) {
        _iconImgV = [[UIImageView alloc] initWithFrame:CGRectZero];
    }
    return _iconImgV;
}

- (UILabel*)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _titleLabel.font = PoppinsFontMedium(FontSize18);
        _titleLabel.textColor = Color_Theme_131F27;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.numberOfLines = 0;
    }
    return _titleLabel;
}

- (UIButton*)modeBtn
{
    if (!_modeBtn) {
        _modeBtn = [[UIButton alloc] initWithFrame:CGRectZero];
        _modeBtn.layer.cornerRadius = 8.f;
        [_modeBtn setBackgroundColor:Color_Theme_CFE9EF];
        _modeBtn.titleLabel.font = PoppinsFontRegular(FontSize14);
        [_modeBtn setTitleColor:Color_Theme_131F27 forState:UIControlStateNormal];
        [_modeBtn addTarget:self action:@selector(modeButtonClick:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _modeBtn;
}

@end
