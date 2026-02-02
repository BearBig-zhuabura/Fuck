//
//  CRTaskRecordDetailView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import "CRTaskRecordDetailView.h"
#import "CRCommonViews.h"
@interface CRTaskRecordDetailView()
@property (nonatomic, strong) UILabel *modeLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) UIView *detailView;
@end

@implementation CRTaskRecordDetailView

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
    self.backgroundColor = Color_White;
    self.layer.cornerRadius = 16.f;
    self.layer.masksToBounds = YES;
    
    [self addSubview:self.modeLabel];
    [self addSubview:self.statusLabel];
    [self addSubview:self.descLabel];
    [self addSubview:self.timeLabel];
    
    [self.statusLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(75);
        make.right.equalTo(self).offset(-16);
        make.top.equalTo(self).offset(20);
    }];
    
    [self.modeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(16);
        make.top.equalTo(self).offset(20);
        make.right.equalTo(self.statusLabel.mas_left).offset(-8);
    }];
    
    [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.modeLabel);
        make.top.equalTo(self.modeLabel.mas_bottom).offset(8);
        make.right.equalTo(self).offset(-16);
    }];
    
    [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.modeLabel);
        make.top.equalTo(self.descLabel.mas_bottom).offset(8);
        make.right.equalTo(self).offset(-16);
    }];
    
    self.detailView = [[UIView alloc] initWithFrame:CGRectZero];
    [self addSubview:self.detailView];
    [self.detailView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self).inset(16);
        make.top.equalTo(self.timeLabel.mas_bottom).offset(12);
        make.bottom.equalTo(self).offset(-20);
        make.height.offset(184);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithRecordData:(NSArray*)data
{
    for (int i = 0; i<data.count; i++) {
        NSDictionary *item = data[i];
        UIView *view = [CRCommonViews createCircleViewWithBgColor:Color_Theme_CFE9EF radius:16.f];
        view.frame = CGRectMake(0, i*64, Screen_W-80, 56);
        [self.detailView addSubview:view];
        
        UILabel *titleLabel = [CRCommonViews createTitleLabelWithText:item[@"title"] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize16)];
        [view addSubview:titleLabel];
        [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(view).offset(16);
            make.centerY.equalTo(view);
            make.width.offset(72);
        }];
        UILabel *valLabel = nil;
        NSString *isDouble = item[@"isDouble"];
        if (isDouble) {
            valLabel = [CRCommonViews createLabelWithVal1:item[@"val1"] val2:item[@"val2"] val1Unit:item[@"val1Unit"] val2Unit:item[@"val2Unit"] textColor:Color_Theme_131F27 unitColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize28) unitFont:PoppinsFontMedium(FontSize12)];
        }else{
            valLabel = [CRCommonViews createLabelWithVal:item[@"val"] valUnit:item[@"valUnit"] textColor:Color_Theme_131F27 unitColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize28) unitFont:PoppinsFontMedium(FontSize12)];
        }
        valLabel.textAlignment = NSTextAlignmentRight;
        [view addSubview:valLabel];
        [valLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(view).offset(-16);
            make.centerY.equalTo(view);
            make.left.equalTo(titleLabel.mas_right).offset(8);
        }];
    }
}

#pragma mark - Private Methods


#pragma mark - Setters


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
