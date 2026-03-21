//
//  CRDeviceStatesView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/20.
//

#import "CRDeviceStatesView.h"
#import "CRCommonViews.h"
#import "CRDeviceModel.h"
@interface CRDeviceStatesView()
{
    BOOL _isChargeing;
}
@property(nonatomic, strong)UIImageView *powerImgv;
@property(nonatomic, strong)UILabel *powerLabel;
@property(nonatomic, strong)UILabel *powerPercentLabel;
@property(nonatomic, strong)UILabel *statesLabel;
@end

@implementation CRDeviceStatesView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        _isChargeing = NO;
        [self layoutCustomViews];
    }
    return self;
}

- (void)dealloc
{
    [self stopHeartbeatAnimation];
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    UIView *sView = [[UIView alloc] initWithFrame:CGRectZero];
    [self addSubview:sView];
    [sView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(self);
        make.height.offset(45);
    }];
    
    UILabel *label = [CRCommonViews createDescLabelWithText:@"%" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize12)];
    [sView addSubview:label];
    self.powerPercentLabel = label;
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(12);
        make.right.bottom.equalTo(sView);
    }];
    UIImageView *pImgV =  [[UIImageView alloc] initWithFrame:CGRectZero];
    pImgV.image = [UIImage imageNamed:@"power"];
    [sView addSubview:pImgV];
    self.powerImgv = pImgV;
    [pImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.left.bottom.equalTo(sView);
    }];
    
    [sView addSubview:self.powerLabel];
    [self.powerLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(35);
        make.bottom.equalTo(sView);
        make.left.equalTo(pImgV.mas_right).offset(2);
        make.right.equalTo(label.mas_left).offset(-2);
    }];
    [self addSubview:self.statesLabel];
    [self.statesLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.bottom.equalTo(self);
        make.top.equalTo(sView.mas_bottom).offset(8);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods

- (void)configViewWithModel:(CRDeviceModel*)model
{
    if (model.status > 0) {
        self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"standBy"]];
        self.statesLabel.textColor = Color_Theme_131F27;
        self.powerLabel.text = [NSString stringWithFormat:@"%ld",model.battery];
        self.powerLabel.textColor = Color_Theme_131F27;
        
        if (model.status == 2) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"underwaterOperation"]];
        }
        
        if (model.status == 3) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"underwaterCommunication"]];
        }
        
        
        if (model.battery <= 20) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"lowPower"]];
            self.statesLabel.textColor = Color_Theme_FF4433;
            self.powerLabel.textColor = Color_Theme_FF4433;
            self.powerPercentLabel.textColor = Color_Theme_FF4433;
        }
        
        if (model.status == 5) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"charging"]];
            self.statesLabel.textColor = Color_Theme_34C759;
            if (!_isChargeing) {
                [self startHeartbeatAnimation];
            }
        }else{
            [self stopHeartbeatAnimation];
        }
        
        if (model.status == 6) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"upgrading"]];
        }
        
    }else{
        self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"offline"]];
        self.statesLabel.textColor = Color_Theme_131F27_40;
    }
}


- (void)configViewWithData:(NSDictionary*)data
{
    NSDictionary *buttonSignal = data[@"button_signal"];
    NSNumber *button_signal_value = buttonSignal[@"value"];
    ///设备正常在线
    if ([button_signal_value integerValue] == 0) {
        self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"standBy"]];
        self.statesLabel.textColor = Color_Theme_131F27;
        
        NSDictionary *batteryInfo = data[@"battery_info"];
        NSNumber *battery_value_percent = batteryInfo[@"battery_value_percent"];
        self.powerLabel.text = [NSString stringWithFormat:@"%@",battery_value_percent];
        
//        if ([button_signal_value integerValue] == 2) {
//            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"underwaterOperation"]];
//        }
//        
//        if ([button_signal_value integerValue] == 3) {
//            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"underwaterCommunication"]];
//        }
        
        if ([battery_value_percent integerValue] <= 20) {
            self.powerImgv.image = Image(@"low_power");
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"lowPower"]];
            self.statesLabel.textColor = Color_Theme_FF4433;
            self.powerLabel.textColor = Color_Theme_FF4433;
            self.powerPercentLabel.textColor = Color_Theme_FF4433;
        }else{
            self.powerImgv.image = Image(@"power");
            self.powerLabel.textColor = Color_Theme_131F27;
            self.powerPercentLabel.textColor = Color_Theme_131F27;
        }
        
        
        NSDictionary *chargingStateInfo = batteryInfo[@"charging_state"];
        NSNumber *charging_state = chargingStateInfo[@"value"];
        
        if ([charging_state integerValue] == 1) {
            self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"charging"]];
            self.statesLabel.textColor = Color_Theme_34C759;
            if (!_isChargeing) {
                [self startHeartbeatAnimation];
            }
        }else{
            [self stopHeartbeatAnimation];
        }
    }else{
        self.statesLabel.text = [NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"offline"]];
        self.statesLabel.textColor = Color_Theme_131F27_40;
        self.powerImgv.image = Image(@"power");
        self.powerLabel.textColor = Color_Theme_131F27;
        self.powerPercentLabel.textColor = Color_Theme_131F27;
    }
}

- (void)resetChargeValue
{
    _isChargeing = NO;
}

#pragma mark - Private Methods
- (void)startHeartbeatAnimation
{
    _isChargeing = YES;
    // 先停止可能正在运行的动画，避免重复添加
    [self stopHeartbeatAnimation];
    // 创建心跳动画组
    CAAnimationGroup *heartbeatGroup = [CAAnimationGroup animation];
    heartbeatGroup.duration = 1.0; // 每隔1秒一次
    heartbeatGroup.repeatCount = HUGE_VALF; // 无限重复
    heartbeatGroup.removedOnCompletion = NO;
    heartbeatGroup.fillMode = kCAFillModeForwards;
    
    // 缩放动画 - 模拟心跳效果
    CABasicAnimation *scaleAnimation = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
    scaleAnimation.fromValue = @1.0;    // 原始大小
    scaleAnimation.toValue = @1.5;      // 放大到1.2倍
    scaleAnimation.duration = 0.5;     // 放大时长
    scaleAnimation.autoreverses = YES;  // 自动反向（缩小回原大小）
    
    heartbeatGroup.animations = @[scaleAnimation];
    
    // 添加动画到imageView
    [self.powerImgv.layer addAnimation:heartbeatGroup forKey:@"heartbeatAnimation"];
}

- (void)stopHeartbeatAnimation
{
    // 移除心跳动画
    [self.powerImgv.layer removeAnimationForKey:@"heartbeatAnimation"];
    // 恢复原始变换
    self.powerImgv.transform = CGAffineTransformIdentity;
}


#pragma mark - Setters


#pragma mark - Getters
- (UILabel*)statesLabel
{
    if (!_statesLabel) {
        _statesLabel = [CRCommonViews createTitleLabelWithText:[NSString stringWithFormat:@"· %@",[[WPLanguageUtil sharedManager]localizedStringForKey:@"offline"]] textColor:Color_Theme_131F27_40 textFont:PoppinsFontMedium(FontSize14)];
    }
    return _statesLabel;
}

- (UILabel*)powerLabel
{
    if (!_powerLabel) {
        _powerLabel = [CRCommonViews createTitleLabelWithText:@"0" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize44)];
        _powerLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _powerLabel;
}

@end
