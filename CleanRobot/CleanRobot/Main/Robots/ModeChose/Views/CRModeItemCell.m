//
//  CRModeItemCell.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import "CRModeItemCell.h"
#import "CRCommonViews.h"
#import "WPSegmentedControl.h"
@interface CRModeItemCell ()
@property (nonatomic, strong)UIView *maskView;
@property (nonatomic, strong)UIButton *selectedBtn;
@property (nonatomic, strong)UIImageView *modeImgv;
@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UILabel *descLabel;
@property (nonatomic, strong)UIView *bView;
@property (nonatomic, strong)UILabel *subLabel;
@property (nonatomic, strong)WPSegmentedControl *segmentControl;
@property (nonatomic, strong)UILabel *bDescLabel;
@property (nonatomic, strong)NSIndexPath *indexPath;
@property (nonatomic, strong)NSDictionary *data;
@end

@implementation CRModeItemCell

#pragma mark - Life Cycle

static NSString * const kCellID = @"CRModeItemCell";

+ (instancetype)cellWithTableView:(UITableView *)tableView
{
    CRModeItemCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellID];
    if (!cell) {
        cell = [[CRModeItemCell alloc] initWithStyle:0 reuseIdentifier:kCellID];
    }
    return cell;
}


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    self.backgroundColor = Color_Clear;
    self.contentView.backgroundColor = Color_White;
    self.contentView.layer.cornerRadius = 16.f;
    self.contentView.layer.masksToBounds = YES;
    UIView *topView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.contentView addSubview:topView];
    [topView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(84);
        make.left.top.right.equalTo(self.contentView);
    }];
    
    [topView addSubview:self.modeImgv];
    [topView addSubview:self.selectedBtn];
    [topView addSubview:self.titleLabel];
    [topView addSubview:self.descLabel];
    
    [self.modeImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(topView);
        make.left.equalTo(topView).offset(20);
        make.width.height.offset(40);
    }];
    
    [self.selectedBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(topView);
        make.right.equalTo(topView).offset(-20);
        make.width.height.offset(40);
    }];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.modeImgv.mas_right).offset(20);
        make.right.equalTo(self.selectedBtn.mas_left).offset(-20);
        make.top.equalTo(topView).offset(18);
    }];
    
    [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.modeImgv.mas_right).offset(20);
        make.right.equalTo(self.selectedBtn.mas_left).offset(-20);
        make.top.equalTo(self.titleLabel.mas_bottom).offset(0);
    }];
    
    [self.contentView addSubview:self.bView];
    [self.bView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.contentView);
        make.top.equalTo(topView.mas_bottom);
        make.height.offset(101);
    }];
    
    UIView *lineView = [CRCommonViews createLineViewWithBgColor:Color_Theme_131F27_4];
    [self.bView addSubview:lineView];
    [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(1);
        make.top.left.right.equalTo(self.bView);
    }];
    
    [self.bView addSubview:self.subLabel];
    [self.bView addSubview:self.segmentControl];
    [self.bView addSubview:self.bDescLabel];
    [self.subLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(lineView.mas_bottom).offset(8);
        make.left.right.equalTo(self.bView).inset(20);
    }];
    [self.segmentControl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.subLabel.mas_bottom).offset(8);
        make.left.right.equalTo(self.bView).inset(20);
        make.height.offset(32);
    }];
    [self.bDescLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.segmentControl.mas_bottom).offset(4);
        make.left.right.equalTo(self.bView).inset(20);
        make.bottom.equalTo(self.bView);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)selectedClick
{
    NSMutableDictionary *selectModeData = [NSMutableDictionary dictionary];
    selectModeData[@"title"] = self.data[@"title"];
    selectModeData[@"icon"] = self.data[@"icon"];
    selectModeData[@"modeValue"] = self.data[@"value"];
    NSArray *preferences = self.data[@"preferences"];
    NSDictionary *pre = preferences[self.segmentControl.selectedSegmentIndex];
    selectModeData[@"preTitle"] = pre[@"title"];
    selectModeData[@"preValue"] = pre[@"value"];
    if ([self.delegate respondsToSelector:@selector(crModeItemCellDelegateWithData:)]) {
        [self.delegate crModeItemCellDelegateWithData:selectModeData];
    }
}

#pragma mark - Network requests


#pragma mark - Public Methods
+ (CGFloat)cellHeight
{
    return 84;
}

+ (CGFloat)selectedCellHeight
{
    return 185;
}

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath data:(NSDictionary*)data selectedMode:(NSString*)selectedMode
{
    self.indexPath = indexPath;
    self.data = data;
    self.modeImgv.image = Image(data[@"icon"]);
    self.titleLabel.text = data[@"title"];
    self.descLabel.text = data[@"desc"];
    self.selectedBtn.selected = [selectedMode isEqualToString:data[@"title"]];
    self.bView.hidden = !self.selectedBtn.selected;
    if (!self.bView.hidden) {
        self.subLabel.text = data[@"bTitle"];
        self.segmentControl.segmentTitles = data[@"preferences"];
        self.segmentControl.selectedSegmentIndex = [data[@"preSelectedIdx"] integerValue];
        self.bDescLabel.text = data[@"bDesc"];
    }
    [self setCellEnabled:![data[@"title"] isEqualToString:@"Area Mode"]];
}
#pragma mark - Private Methods
#pragma mark - 设置Cell的禁用/启用状态
- (void)setCellEnabled:(BOOL)enabled
{
    if (enabled) {
        // 启用状态：移除滤镜，恢复正常显示
        self.contentView.layer.sublayers = [self.contentView.layer.sublayers filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id  _Nullable obj, NSDictionary<NSString *,id> * _Nullable bindings) {
            return ![obj isKindOfClass:[CIFilter class]];
        }]];
        self.contentView.alpha = 1.0;
    } else {
        // 禁用状态：添加灰度滤镜
        CIFilter *grayFilter = [CIFilter filterWithName:@"CIPhotoEffectMono"];
        CALayer *filterLayer = [CALayer layer];
        filterLayer.frame = self.contentView.bounds;
        filterLayer.filters = @[grayFilter];
        [self.contentView.layer addSublayer:filterLayer];
        // 可选：稍微降低透明度，增强禁用视觉效果
        self.contentView.alpha = 0.3;
    }
    self.userInteractionEnabled = enabled;
}

#pragma mark - Setters


#pragma mark - Getters
- (UIButton*)selectedBtn
{
    if (!_selectedBtn) {
        _selectedBtn = [[UIButton alloc] initWithFrame:CGRectZero];
        [_selectedBtn addTarget:self action:@selector(selectedClick) forControlEvents:UIControlEventTouchUpInside];
        [_selectedBtn setImage:Image(@"no_selected") forState:UIControlStateNormal];
        [_selectedBtn setImage:Image(@"selected2") forState:UIControlStateSelected];

    }
    return _selectedBtn;
}

- (UIImageView*)modeImgv
{
    if (!_modeImgv) {
        _modeImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
        _modeImgv.image = [UIImage imageNamed:@"standard_mode"];
    }
    return _modeImgv;
}

- (UILabel*)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = [CRCommonViews createTitleLabelWithText:@"Standard Mode" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize16)];
    }
    return _titleLabel;
}
- (UILabel*)descLabel
{
    if (!_descLabel) {
        _descLabel = [CRCommonViews createDescLabelWithText:@"Floor + Wall + Waterline\nmulti-clean mode" textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize12)];
    }
    return _descLabel;
}

- (UIView*)bView
{
    if (!_bView) {
        _bView = [[UIView alloc]initWithFrame:CGRectZero];
        _bView.hidden = YES;
    }
    return _bView;
}

- (UILabel*)subLabel
{
    if (!_subLabel) {
        _subLabel = [CRCommonViews createDescLabelWithText:@"Preference" textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize12)];
    }
    return _subLabel;
}
- (UILabel*)bDescLabel
{
    if (!_bDescLabel) {
        _bDescLabel = [CRCommonViews createDescLabelWithText:@"Normal gear will take average cleaning time." textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    }
    return _bDescLabel;
}

- (WPSegmentedControl*)segmentControl
{
    if (!_segmentControl) {
        _segmentControl = [[WPSegmentedControl alloc] initWithFrame:CGRectZero radios:16.f selectedBgColor:Color_Theme_CFE9EF selectedColor:Color_Theme_131F27];
    }
    return _segmentControl;
}

@end
