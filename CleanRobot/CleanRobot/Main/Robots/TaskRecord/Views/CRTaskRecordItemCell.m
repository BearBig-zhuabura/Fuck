//
//  CRTaskRecordItemCell.m
//  CleanRobot
//
//  Created by YJKJ on 2026/1/30.
//

#import "CRTaskRecordItemCell.h"
#import "CRCommonViews.h"
@interface CRTaskRecordItemCell ()
@property (nonatomic, strong) UILabel *modeLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) MASConstraint *bottomConstraint;
@end

@implementation CRTaskRecordItemCell

#pragma mark - Life Cycle

static NSString * const kCellID = @"CRTaskRecordItemCell";

+ (instancetype)cellWithTableView:(UITableView *)tableView
{
    CRTaskRecordItemCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellID];
    if (!cell) {
        cell = [[CRTaskRecordItemCell alloc] initWithStyle:0 reuseIdentifier:kCellID];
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
    self.backgroundColor =Color_Clear;
    UIView *cView = [[UIView alloc]initWithFrame:CGRectZero];
    cView.backgroundColor = Color_White;
    cView.layer.cornerRadius = 16.f;
    cView.layer.masksToBounds = YES;
    [self.contentView addSubview:cView];
    
    [cView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView);
        make.left.equalTo(self.contentView).offset(20);
        make.right.equalTo(self.contentView).offset(-20);
        self.bottomConstraint = make.bottom.equalTo(self.contentView).offset(-12).constraint;
    }];
    
    [cView addSubview:self.modeLabel];
    [cView addSubview:self.statusLabel];
    [cView addSubview:self.descLabel];
    [cView addSubview:self.timeLabel];
    
    [self.statusLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(75);
        make.right.equalTo(cView).offset(-16);
        make.top.equalTo(cView).offset(20);
    }];
    
    [self.modeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(cView).offset(16);
        make.top.equalTo(cView).offset(20);
        make.right.equalTo(self.statusLabel.mas_left).offset(-8);
    }];
    
    [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.modeLabel);
        make.top.equalTo(self.modeLabel.mas_bottom).offset(8);
        make.right.equalTo(cView).offset(-16);
    }];
    
    [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.modeLabel);
        make.top.equalTo(self.descLabel.mas_bottom).offset(8);
        make.right.equalTo(cView).offset(-16);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network requests


#pragma mark - Public Methods
+ (CGFloat)cellHeight
{
    return 120;
}

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath
{
    
}
#pragma mark - Private Methods


#pragma mark - Setters
- (void)setIsLastCellInSection:(BOOL)isLastCellInSection
{
    _isLastCellInSection = isLastCellInSection;
    if (isLastCellInSection) {
        [self.bottomConstraint setOffset:0];
    } else {
        [self.bottomConstraint setOffset:-12];
    }
}

#pragma mark - Getters
- (UILabel*)modeLabel
{
    if (!_modeLabel) {
        _modeLabel = [CRCommonViews createTitleLabelWithText:@"Mode Name" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    }
    return _modeLabel;
}

- (UILabel*)statusLabel
{
    if (!_statusLabel) {
        _statusLabel = [CRCommonViews createDescLabelWithText:@"unfinished" textColor:Color_Theme_FF4433 textFont:PoppinsFontRegular(FontSize14)];
    }
    return _statusLabel;
}

- (UILabel*)descLabel
{
    if (!_descLabel) {
        _descLabel = [CRCommonViews createDescLabelWithText:@"Floor+Wall+Waterline x3" textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize14)];
    }
    return _descLabel;
}

- (UILabel*)timeLabel
{
    if (!_timeLabel) {
        _timeLabel = [CRCommonViews createDescLabelWithText:@"2025/12/30  14:07" textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize14)];
    }
    return _timeLabel;
}

@end
