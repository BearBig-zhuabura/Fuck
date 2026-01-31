//
//  CRAgreementView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import "CRAgreementView.h"

@interface CRAgreementView()
@end

@implementation CRAgreementView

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
    // 勾选按钮
    UIButton *checkBtn = [[UIButton alloc] init];
    [checkBtn setImage:[UIImage imageNamed:@"radio"] forState:UIControlStateNormal];
    [checkBtn setImage:[UIImage imageNamed:@"radio_sel"] forState:UIControlStateSelected];
    [checkBtn addTarget:self action:@selector(checkClick:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:checkBtn];
    [checkBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self);
        make.top.equalTo(self).offset(7);
        make.width.height.offset(16);
    }];
    
    // 协议文本
    UILabel *textLabel = [[UILabel alloc] init];
    textLabel.font = PoppinsFontRegular(FontSize12);
    textLabel.text = @"I have read and understood the Privacy Policy and agree to the User Agreement";
    textLabel.textColor = Color_Theme_131F27_40;
    textLabel.numberOfLines = 2;
    
    [self addSubview:textLabel];
    [textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(checkBtn.mas_right).offset(8);
        make.right.equalTo(self);
        make.centerY.equalTo(self);
    }];
    
    [textLabel wp_setClickableTextStyleWithColor:Color_Theme_131F27
                                                 font:PoppinsFontSemiBold(FontSize12)
                                           isUnderline:YES];
    [textLabel wp_addClickableTexts:@[@"Privacy Policy", @"User Agreement"] clickBlock:^(UILabel *label, NSString *tapText, NSRange range) {
        if ([tapText isEqualToString:@"Privacy Policy"]) {
            
        } else if ([tapText isEqualToString:@"User Agreement"]) {
            
        }
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)checkClick:(UIButton*)sender
{
    sender.selected = !sender.selected;
    if ([self.delegate respondsToSelector:@selector(crAgreementViewDelegateWithIsCheck:)]) {
        [self.delegate crAgreementViewDelegateWithIsCheck:sender.selected];
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configView
{
    
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters



@end
