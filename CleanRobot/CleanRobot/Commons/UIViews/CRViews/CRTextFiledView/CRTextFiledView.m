//
//  CRWifiNameView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import "CRTextFiledView.h"

@interface CRTextFiledView()<UITextFieldDelegate>
@property (nonatomic, strong)UIView *textView;
@property (nonatomic, strong)UITextField *textField;

@end

@implementation CRTextFiledView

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
    [self addSubview:self.textView];
    [self.textView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.equalTo(self);
        make.height.offset(64);
    }];
    
    UIImageView *iconImgv = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"email"]];
    [self.textView addSubview:iconImgv];
    [iconImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(24);
        make.height.offset(24);
        make.left.equalTo(self.textView).offset(20);
        make.centerY.equalTo(self.textView.mas_centerY);
    }];
    
    [self.textView addSubview:self.textField];
    [self.textField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(iconImgv.mas_right).offset(8);
        make.right.equalTo(self.textView).offset(-20);;
        make.centerY.equalTo(self.textView.mas_centerY);
    }];
}


#pragma mark - System Delegate
- (void)textFieldDidEndEditing:(UITextField *)textField
{
    [self checkText];
}

#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithText:(NSString *)text
{
    self.textField.text = text;
}

#pragma mark - Private Methods
- (void)checkText
{
    if ([self.delegate respondsToSelector:@selector(crTextFiledViewDelegateWithText:isValid:)]) {
        [self.delegate crTextFiledViewDelegateWithText:self.textField.text isValid:![self.textField.text isEqualToString:@""]];
    }
}

#pragma mark - Setters


#pragma mark - Getters
- (UIView*)textView
{
    if (!_textView) {
        _textView = [[UIView alloc] initWithFrame:CGRectZero];
        _textView.backgroundColor = Color_White;
        _textView.layer.cornerRadius = 32.f;
        _textView.layer.masksToBounds = YES;
    }
    return _textView;
}

- (UITextField*)textField
{
    if (!_textField) {
        _textField = [[UITextField alloc] initWithFrame:CGRectZero];
        _textField.delegate = self;
        _textField.textColor = Color_Theme_131F27;
        _textField.font = PoppinsFontRegular(FontSize16);
        [_textField setAttributedPlaceholder:[[NSAttributedString alloc]initWithString:[[WPLanguageUtil sharedManager] localizedStringForKey:@"enterWifiName"] attributes:@{NSForegroundColorAttributeName:Color_Theme_131F27_40,NSFontAttributeName:PoppinsFontRegular(FontSize16)}]];
        _textField.textAlignment = NSTextAlignmentLeft;
        _textField.textContentType = UITextContentTypeEmailAddress;
    }
    return  _textField;
}



@end
