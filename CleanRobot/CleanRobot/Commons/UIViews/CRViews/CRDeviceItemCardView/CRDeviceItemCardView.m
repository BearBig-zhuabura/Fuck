//
//  CRDeviceItemCardView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import "CRDeviceItemCardView.h"
#import "CRCommonViews.h"
#import "CRDeviceModel.h"
@interface CRDeviceItemCardView()
@property(nonatomic, strong)UILabel *nameLabel;
@property(nonatomic, strong)UILabel *statesLabel;
@property(nonatomic, strong)UIImageView *dImgv;
@property(nonatomic, strong)UIImageView *pImgv;
@property(nonatomic, strong)UILabel *powerLabel;
@end

@implementation CRDeviceItemCardView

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
    UIView *bView = [[UIView alloc]initWithFrame:CGRectZero];
    bView.layer.cornerRadius = 20.f;
    bView.layer.masksToBounds = YES;
    bView.backgroundColor = Color_Theme_CFE9EF;
    [self addSubview:bView];
    [bView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self);
        make.left.right.equalTo(self).inset(10);
        make.height.offset(100);
    }];
    
    UIImageView *bgImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
    bgImgv.image = Image(@"device_bg");
    [self addSubview:bgImgv];
    [bgImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self);
        make.width.offset(Screen_W - 20);
        make.bottom.equalTo(self).offset(-20);
    }];
    
    [self addSubview:self.nameLabel];
    [self addSubview:self.statesLabel];
    
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.equalTo(self).offset(24);
        make.right.equalTo(self).offset(-24);
//        make.width.offset(180);
    }];
    
    [self.statesLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(24);
        make.top.equalTo(self.nameLabel.mas_bottom).offset(4);
        make.height.offset(18);
    }];
    
//    UIView *rView = [[UIView alloc] initWithFrame:CGRectZero];
//    [self addSubview:rView];
//    [rView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.right.equalTo(self).inset(24);
//        make.height.offset(45);
//    }];
//    
//    UILabel *label = [CRCommonViews createDescLabelWithText:@"%" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
//    [rView addSubview:label];
//    [label mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.width.offset(12);
//        make.right.bottom.equalTo(rView);
//    }];
//    [rView addSubview:self.pImgv];
//    [self.pImgv mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.width.height.offset(24);
//        make.left.bottom.equalTo(rView);
//    }];
//    
//    [rView addSubview:self.powerLabel];
//    [self.powerLabel mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.height.offset(35);
//        make.bottom.equalTo(rView);
//        make.left.equalTo(self.pImgv.mas_right).offset(2);
//        make.right.equalTo(label.mas_left).offset(-2);
//    }];
//    
    [self addSubview:self.dImgv];
    [self.dImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(287);
        make.top.equalTo(self.statesLabel.mas_bottom).offset(7);
        make.centerX.equalTo(self);
    }];
    
    UIButton *enterBtn = [[UIButton alloc] initWithFrame:CGRectZero];
    [enterBtn setImage:Image(@"enter") forState:UIControlStateNormal];
    [enterBtn setTitle:@"Enter" forState:UIControlStateNormal];
    [enterBtn setTitleColor:Color_Theme_131F27 forState:UIControlStateNormal];
    enterBtn.titleLabel.font = PoppinsFontRegular(FontSize24);
    [enterBtn changeImageAndTitleWithSpace:2];
    [self addSubview:enterBtn];
    [enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(100);
        make.height.offset(24);
        make.bottom.equalTo(self).offset(-24);
        make.centerX.equalTo(self);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithModel:(CRDeviceModel*)model
{
    self.nameLabel.text = model.deviceName;
    
    if (model.status > 0) {
        self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"standBy"]];
        self.statesLabel.textColor = Color_Theme_131F27;
        
        
        if (model.status == 2) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"underwaterOperation"]];
            self.statesLabel.textColor = Color_Theme_131F27;
        }
        
        if (model.status == 3) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"underwaterCommunication"]];
            self.statesLabel.textColor = Color_Theme_131F27;
        }
        
        if (model.battery <= 20) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"lowPower"]];
            self.statesLabel.textColor = Color_Theme_FF4433;
        }
        
        if (model.status == 5) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"charging"]];
            self.statesLabel.textColor = Color_Theme_34C759;
        }
        
        if (model.status == 6) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"upgrading"]];
            self.statesLabel.textColor = Color_Theme_131F27;
        }
        
    }else{
        self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"offline"]];
        self.statesLabel.textColor = Color_Theme_131F27_40;
    }
}

- (void)configViewWithDeviceData:(NSDictionary*)data
{
    self.powerLabel.text = data[@"battery"];
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)dImgv
{
    if (!_dImgv) {
        _dImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
        _dImgv.image = [UIImage imageNamed:@"robot1"];
    }
    return _dImgv;
}

- (UILabel*)nameLabel
{
    if (!_nameLabel) {
        _nameLabel = [CRCommonViews createTitleLabelWithText:@"Product Name" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize20)];
    }
    return _nameLabel;
}

- (UILabel*)statesLabel
{
    if (!_statesLabel) {
        _statesLabel = [CRCommonViews createTitleLabelWithText:@"· Online" textColor:Color_Theme_131F27_40 textFont:PoppinsFontMedium(FontSize14)];
    }
    return _statesLabel;
}

- (UIImageView*)pImgv
{
    if (!_pImgv) {
        _pImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
        _pImgv.image = [UIImage imageNamed:@"power"];
    }
    return _pImgv;
}

- (UILabel*)powerLabel
{
    if (!_powerLabel) {
        _powerLabel = [CRCommonViews createTitleLabelWithText:@"0" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize44)];
    }
    return _powerLabel;
}



@end
