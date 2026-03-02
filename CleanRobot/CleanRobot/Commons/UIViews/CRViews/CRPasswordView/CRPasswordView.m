//
//  CRPasswordView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import "CRPasswordView.h"

@interface CRPasswordView()<UITextFieldDelegate>
{
    BOOL _isShowLeftIcon;
    NSInteger _type; //0 默认  1确认密码 2WIFI密码
}
@property (nonatomic, strong)UIView *pwdView;
@property (nonatomic, strong)UITextField *pwdTextField;
@property (nonatomic, strong)UILabel *pwdCheckLabel;
@end

@implementation CRPasswordView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame isShowLeftIcon:(BOOL)isShowLeftIcon type:(NSInteger)type
{
    if (self = [super initWithFrame:frame]) {
        _isShowLeftIcon = isShowLeftIcon;
        _type = type;
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    [self addSubview:self.pwdView];
    [self.pwdView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.equalTo(self);
        make.height.offset(64);
    }];
    
    UIButton *eyeBtn = [[UIButton alloc] init];
    [eyeBtn setImage:[UIImage imageNamed:@"eyes_off"] forState:UIControlStateNormal];
    [eyeBtn setImage:[UIImage imageNamed:@"eyes_on"] forState:UIControlStateSelected];
    [eyeBtn addTarget:self action:@selector(eyeClick:) forControlEvents:UIControlEventTouchUpInside];
    [self.pwdView addSubview:eyeBtn];
    [eyeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.pwdView).offset(-20);
        make.width.height.offset(24);
        make.centerY.equalTo(self.pwdView.mas_centerY);
    }];
    
    if (_isShowLeftIcon) {
        UIImageView *iconImgv = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"pwd"]];
        [self.pwdView addSubview:iconImgv];
        [iconImgv mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.offset(24);
            make.height.offset(24);
            make.left.equalTo(self.pwdView).offset(20);
            make.centerY.equalTo(self.pwdView.mas_centerY);
        }];
        [self.pwdView addSubview:self.pwdTextField];
        [self.pwdTextField mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(iconImgv.mas_right).offset(8);
            make.right.equalTo(eyeBtn.mas_right).offset(-20);
            make.centerY.equalTo(self.pwdView.mas_centerY);
        }];
    }else{
        [self.pwdView addSubview:self.pwdTextField];
        [self.pwdTextField mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.pwdView).offset(20);
            make.right.equalTo(eyeBtn.mas_right).offset(-10);
            make.centerY.equalTo(self.pwdView.mas_centerY);
        }];
    }
    
    [self addSubview:self.pwdCheckLabel];
    [self.pwdCheckLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.pwdView.mas_bottom);
        make.bottom.equalTo(self);
        make.left.right.equalTo(self).inset(20);
    }];
    
    
}


#pragma mark - System Delegate

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    [self checkPwd];
}

#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)eyeClick:(UIButton*)sender
{
    sender.selected = !sender.selected;
    self.pwdTextField.secureTextEntry = !sender.selected;
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithPwd:(NSString *)pwd
{
    if (_type == 1) {
        if (![pwd isEqualToString:self.pwdTextField.text]) {
            self.pwdView.backgroundColor = Color_Theme_FF4433_10;
            self.pwdCheckLabel.text = [[WPLanguageUtil sharedManager]localizedStringForKey:@"passwordsDonotMatch"];
            [self.pwdCheckLabel mas_updateConstraints:^(MASConstraintMaker *make) {
                make.height.offset(32);
            }];
        }else{
            self.pwdView.backgroundColor = Color_White;
            [self.pwdCheckLabel mas_updateConstraints:^(MASConstraintMaker *make) {
                make.height.offset(0);
            }];
        }
    }
}

#pragma mark - Private Methods
- (void)checkPwd
{
    BOOL isValid = self.pwdTextField.text.length >= 6;
    if ([self.pwdTextField.text isEqualToString:@""]) {
        self.pwdView.backgroundColor = Color_White;
        [self.pwdCheckLabel mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.offset(0);
        }];
    }else{
        if (isValid) {
            self.pwdView.backgroundColor = Color_White;
            [self.pwdCheckLabel mas_updateConstraints:^(MASConstraintMaker *make) {
                make.height.offset(0);
            }];
        }else{
            self.pwdView.backgroundColor = Color_Theme_FF4433_10;
            self.pwdCheckLabel.text = [[WPLanguageUtil sharedManager]localizedStringForKey:@"passwordLength"];
            [self.pwdCheckLabel mas_updateConstraints:^(MASConstraintMaker *make) {
                make.height.offset(32);
            }];
        }
    }
    
    if ([self.delegate respondsToSelector:@selector(crPasswordViewDelegateWithPwd:isValid:type:)]) {
        [self.delegate crPasswordViewDelegateWithPwd:self.pwdTextField.text isValid:isValid type:_type];
    }
}

#pragma mark - Setters


#pragma mark - Getters
- (UIView*)pwdView
{
    if (!_pwdView) {
        _pwdView = [[UIView alloc] initWithFrame:CGRectZero];
        _pwdView.backgroundColor = Color_White;
        _pwdView.layer.cornerRadius = 32.f;
        _pwdView.layer.masksToBounds = YES;
    }
    return _pwdView;
}

- (UITextField*)pwdTextField
{
    if (!_pwdTextField) {
        _pwdTextField = [[UITextField alloc] initWithFrame:CGRectZero];
        _pwdTextField.delegate = self;
        _pwdTextField.textColor = Color_Theme_131F27;
        _pwdTextField.font = PoppinsFontRegular(FontSize16);
        if (_type == 1 || _type == 2) {
            [self.pwdTextField setAttributedPlaceholder:[[NSAttributedString alloc]initWithString: [[WPLanguageUtil sharedManager]localizedStringForKey:@"confirmPassword"] attributes:@{NSForegroundColorAttributeName:Color_Theme_131F27_40,NSFontAttributeName:PoppinsFontRegular(FontSize16)}]];
        }else{
            [self.pwdTextField setAttributedPlaceholder:[[NSAttributedString alloc]initWithString: [[WPLanguageUtil sharedManager]localizedStringForKey:@"enterPassword"] attributes:@{NSForegroundColorAttributeName:Color_Theme_131F27_40,NSFontAttributeName:PoppinsFontRegular(FontSize16)}]];
        }
        _pwdTextField.secureTextEntry = YES;
        _pwdTextField.textAlignment = NSTextAlignmentLeft;
        _pwdTextField.textContentType = UITextContentTypePassword;
    }
    return  _pwdTextField;
}

- (UILabel*)pwdCheckLabel
{
    if (!_pwdCheckLabel) {
        _pwdCheckLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _pwdCheckLabel.numberOfLines = 0;
        _pwdCheckLabel.textColor = Color_Theme_FF4433;
        _pwdCheckLabel.font = PoppinsFontRegular(FontSize12);
        _pwdCheckLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _pwdCheckLabel;
}


@end
