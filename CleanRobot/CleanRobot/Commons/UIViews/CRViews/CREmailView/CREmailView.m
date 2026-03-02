//
//  CREmailView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/15.
//

#import "CREmailView.h"

@interface CREmailView()<UITextFieldDelegate>
@property (nonatomic, strong)UIView *emailView;
@property (nonatomic, strong)UITextField *emailTextField;
@property (nonatomic, strong)UILabel *emailCheckLabel;
@end

@implementation CREmailView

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
    [self addSubview:self.emailView];
    [self.emailView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.equalTo(self);
        make.height.offset(64);
    }];
    
    UIImageView *iconImgv = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"email"]];
    [self.emailView addSubview:iconImgv];
    [iconImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(24);
        make.height.offset(24);
        make.left.equalTo(self.emailView).offset(20);
        make.centerY.equalTo(self.emailView.mas_centerY);
    }];
    
    [self.emailView addSubview:self.emailTextField];
    [self.emailTextField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(iconImgv.mas_right).offset(8);
        make.right.equalTo(self.emailView).offset(-20);;
        make.centerY.equalTo(self.emailView.mas_centerY);
    }];
    
    [self addSubview:self.emailCheckLabel];
    [self.emailCheckLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.emailView.mas_bottom);
        make.bottom.equalTo(self);
        make.left.right.equalTo(self).inset(20);
    }];
}


#pragma mark - System Delegate

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    [self checkEmail];
}

#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithText:(NSString*)text
{
    if (WPStrIsNotEmpty(text)) {
        self.emailTextField.text = text;
    }
}

#pragma mark - Private Methods
- (void)checkEmail
{
    BOOL isValid = [NSString checkEmail:self.emailTextField.text];
    if ([self.emailTextField.text isEqualToString:@""]) {
        self.emailView.backgroundColor = Color_White;
        [self.emailCheckLabel mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.offset(0);
        }];
    }else{
        if (isValid) {
            self.emailView.backgroundColor = Color_White;
            [self.emailCheckLabel mas_updateConstraints:^(MASConstraintMaker *make) {
                make.height.offset(0);
            }];
        }else{
            self.emailView.backgroundColor = Color_Theme_FF4433_10;
            self.emailCheckLabel.text = [[WPLanguageUtil sharedManager] localizedStringForKey:@"invalidEmailFormat"];
            [self.emailCheckLabel mas_updateConstraints:^(MASConstraintMaker *make) {
                make.height.offset(32);
            }];
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(crEmailViewDelegateWithText:isValid:)]) {
        [self.delegate crEmailViewDelegateWithText:self.emailTextField.text isValid:isValid];
    }
}

#pragma mark - Setters


#pragma mark - Getters

- (UIView*)emailView
{
    if (!_emailView) {
        _emailView = [[UIView alloc] initWithFrame:CGRectZero];
        _emailView.backgroundColor = Color_White;
        _emailView.layer.cornerRadius = 32.f;
        _emailView.layer.masksToBounds = YES;
    }
    return _emailView;
}

- (UITextField*)emailTextField
{
    if (!_emailTextField) {
        _emailTextField = [[UITextField alloc] initWithFrame:CGRectZero];
        _emailTextField.delegate = self;
        _emailTextField.textColor = Color_Theme_131F27;
        _emailTextField.font = PoppinsFontRegular(FontSize16);
        [_emailTextField setAttributedPlaceholder:[[NSAttributedString alloc]initWithString: [[WPLanguageUtil sharedManager] localizedStringForKey:@"enterYourEmail"] attributes:@{NSForegroundColorAttributeName:Color_Theme_131F27_40,NSFontAttributeName:PoppinsFontRegular(FontSize16)}]];
        _emailTextField.textAlignment = NSTextAlignmentLeft;
        _emailTextField.textContentType = UITextContentTypeEmailAddress;
    }
    return  _emailTextField;
}

- (UILabel*)emailCheckLabel
{
    if (!_emailCheckLabel) {
        _emailCheckLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _emailCheckLabel.numberOfLines = 0;
        _emailCheckLabel.textColor = Color_Theme_FF4433;
        _emailCheckLabel.font = PoppinsFontRegular(FontSize12);
        _emailCheckLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _emailCheckLabel;
}

@end
