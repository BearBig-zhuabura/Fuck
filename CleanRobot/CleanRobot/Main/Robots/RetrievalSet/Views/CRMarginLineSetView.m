//
//  CRMarginLineSetView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import "CRMarginLineSetView.h"
#import "CRCommonViews.h"
#import "WPSegmentedControl.h"
@interface CRMarginLineSetView()
@property(nonatomic, strong)UIButton *editBtn;
@property(nonatomic, strong)UILabel *pointSetLabel;
@property(nonatomic, strong)UILabel *timeSetLabel;
@property (nonatomic, strong)WPSegmentedControl *segmentControl;
@property(nonatomic, strong)UIButton *doneBtn;
@end

@implementation CRMarginLineSetView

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
    UIView *topView = [[UIView alloc] initWithFrame:CGRectZero];
    UIView *tagView = [CRCommonViews createCircleViewWithBgColor:Color_Theme_CFE9EF radius:3.f];
    UILabel *titleLabel = [CRCommonViews createTitleLabelWithText:@"Margin Line" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    [topView addSubview:tagView];
    [topView addSubview:titleLabel];
    [topView addSubview:self.editBtn];
    
    [self addSubview:topView];
    
    [topView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.right.equalTo(self);
        make.height.offset(32);
    }];
    
    [tagView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(topView);
        make.left.equalTo(topView);
        make.width.offset(24);
        make.height.offset(6);
    }];
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(topView);
        make.left.equalTo(tagView.mas_right).offset(5);
        make.width.offset(180);
    }];
    
    [self.editBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(60);
        make.height.offset(32);
        make.right.equalTo(topView);
        make.centerY.equalTo(topView);
    }];
    
    
    UIView *setView = [CRCommonViews createCircleViewWithBgColor:Color_Theme_131F27_4 radius:16.f];
    
    [self addSubview:setView];
    [setView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self);
        make.top.equalTo(topView.mas_bottom).offset(8);
        make.height.offset(129);
    }];
    
    UIView *pointView = [[UIView alloc] initWithFrame:CGRectZero];
    
    UIView *tag1View = [CRCommonViews createCircleViewWithBgColor:Color_Theme_EB813B radius:10.f];
    
    UILabel *pointLabel = [CRCommonViews createTitleLabelWithText:@"Retrieval Point" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    
    [pointView addSubview:tag1View];
    [pointView addSubview:pointLabel];
    [pointView addSubview:self.pointSetLabel];
    [setView addSubview:pointView];
    
    [pointView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(64);
        make.top.left.right.equalTo(setView);
    }];
    
    [tag1View mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(20);
        make.left.equalTo(pointView).offset(18);
        make.centerY.equalTo(pointView);
    }];
    [pointLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(150);
        make.left.equalTo(tag1View.mas_right).offset(10);
        make.centerY.equalTo(pointView);
    }];
    [self.pointSetLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(150);
        make.right.equalTo(pointView).offset(-16);
        make.centerY.equalTo(pointView);
    }];
    
    UIView *lineView = [CRCommonViews createLineViewWithBgColor:Color_Theme_131F27_10];
    [setView addSubview:lineView];
    [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(setView).inset(16);
        make.height.offset(1);
        make.top.equalTo(pointView.mas_bottom);
    }];
    
    UIView *timeView = [[UIView alloc] initWithFrame:CGRectZero];
    
    UIImageView *timeImgv = [[UIImageView alloc] initWithImage:Image(@"waiting")];
    
    UILabel *timeLabel = [CRCommonViews createTitleLabelWithText:@"Waiting Time" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    
    [timeView addSubview:timeImgv];
    [timeView addSubview:timeLabel];
    [timeView addSubview:self.timeSetLabel];
    [timeView addSubview:self.segmentControl];
    [setView addSubview:timeView];
    
    [timeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(64);
        make.left.right.equalTo(setView);
        make.top.equalTo(lineView.mas_bottom);
    }];
    
    [timeImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.left.equalTo(timeView).offset(16);
        make.centerY.equalTo(timeView);
    }];
    [timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(150);
        make.left.equalTo(timeImgv.mas_right).offset(8);
        make.centerY.equalTo(timeView);
    }];
    [self.timeSetLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(150);
        make.right.equalTo(timeView).offset(-16);
        make.centerY.equalTo(timeView);
    }];
    
    [self.segmentControl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(timeView).offset(-16);
        make.centerY.equalTo(timeView);
        make.height.offset(32);
        make.width.offset(150);
    }];
    
    
    [self addSubview:self.doneBtn];
    [self.doneBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(0);
        make.top.equalTo(setView.mas_bottom).offset(12);
        make.left.right.bottom.equalTo(self);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)editClick
{
    self.editBtn.hidden = YES;
    self.timeSetLabel.hidden = YES;
    self.segmentControl.hidden = NO;
    [self.doneBtn mas_updateConstraints:^(MASConstraintMaker *make) {
        make.height.offset(56);
    }];
}

- (void)doneClick
{
    self.editBtn.hidden = NO;
    self.timeSetLabel.hidden = NO;
    self.segmentControl.hidden = YES;
    [self.doneBtn mas_updateConstraints:^(MASConstraintMaker *make) {
        make.height.offset(0);
    }];
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configView
{
    
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters

- (UIButton*)editBtn
{
    if (!_editBtn) {
        _editBtn = [CRCommonViews createOpButtonWithTitle:@"Edit" titleColor:Color_Theme_131F27 titleFont:PoppinsFontMedium(FontSize14) bgColor:Color_Theme_CFE9EF radius:16.f borderWidth:0 borderColor:Color_Clear];
        [_editBtn addTarget:self action:@selector(editClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return  _editBtn;
}

- (UILabel*)pointSetLabel
{
    if (!_pointSetLabel) {
        _pointSetLabel = [CRCommonViews createDescLabelWithText:@"Random" textColor:Color_Theme_131F27_40 textFont:PoppinsFontMedium(FontSize14)];
        _pointSetLabel.textAlignment = NSTextAlignmentRight;
    }
    return _pointSetLabel;
}

- (UILabel*)timeSetLabel
{
    if (!_timeSetLabel) {
        _timeSetLabel = [CRCommonViews createDescLabelWithText:@"5min" textColor:Color_Theme_131F27_40 textFont:PoppinsFontMedium(FontSize14)];
        _timeSetLabel.textAlignment = NSTextAlignmentRight;
    }
    return _timeSetLabel;
}

- (WPSegmentedControl*)segmentControl
{
    if (!_segmentControl) {
        _segmentControl = [[WPSegmentedControl alloc] initWithFrame:CGRectZero radios:16.f selectedBgColor:Color_Theme_CFE9EF selectedColor:Color_Theme_131F27];
        _segmentControl.segmentTitles = @[@{@"title":@"5min",@"icon":@""},@{@"title":@"10min",@"icon":@""}];
        _segmentControl.hidden = YES;
    }
    return _segmentControl;
}

- (UIButton*)doneBtn
{
    if (!_doneBtn) {
        _doneBtn = [CRCommonViews createOpButtonWithTitle:@"Done" titleColor:Color_Theme_131F27 titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_CFE9EF radius:16.f borderWidth:0 borderColor:Color_Clear];
        [_doneBtn addTarget:self action:@selector(doneClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return  _doneBtn;
}


@end
