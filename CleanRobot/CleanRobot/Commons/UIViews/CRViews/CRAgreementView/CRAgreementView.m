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
        make.centerY.equalTo(self);
        make.width.height.offset(16);
    }];
    
    // 协议文本
    UILabel *textLabel = [[UILabel alloc] init];
    textLabel.font = PoppinsFontRegular(FontSize12);
    textLabel.text = [NSString stringWithFormat:@"%@%@%@%@", [[WPLanguageUtil sharedManager] localizedStringForKey:@"readUnderstood"],[[WPLanguageUtil sharedManager] localizedStringForKey:@"privacyPolicy"],[[WPLanguageUtil sharedManager] localizedStringForKey:@"agree"],[[WPLanguageUtil sharedManager] localizedStringForKey:@"userAgreement"]];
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
    [textLabel wp_addClickableTexts:@[[[WPLanguageUtil sharedManager] localizedStringForKey:@"privacyPolicy"], [[WPLanguageUtil sharedManager] localizedStringForKey:@"userAgreement"]] clickBlock:^(UILabel *label, NSString *tapText, NSRange range) {
        if ([tapText isEqualToString:[[WPLanguageUtil sharedManager] localizedStringForKey:@"privacyPolicy"]]) {
            if ([self.delegate respondsToSelector:@selector(crAgreementViewDelegateWithClick:)]) {
                [self.delegate crAgreementViewDelegateWithClick:1001];
            }
        } else if ([tapText isEqualToString:[[WPLanguageUtil sharedManager] localizedStringForKey:@"userAgreement"]]) {
            if ([self.delegate respondsToSelector:@selector(crAgreementViewDelegateWithClick:)]) {
                [self.delegate crAgreementViewDelegateWithClick:1000];
            }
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
