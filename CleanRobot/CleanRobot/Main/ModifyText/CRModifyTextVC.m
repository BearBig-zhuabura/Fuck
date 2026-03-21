//
//  CRModifyTextVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/30.
//

#import "CRModifyTextVC.h"
#import "CRCommonViews.h"
@interface CRModifyTextVC ()<UITextFieldDelegate>
@property(nonatomic, strong)UITextField *inputText;
@property(nonatomic, strong)UILabel *textCountLabel;

@end

@implementation CRModifyTextVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:self.titleKey];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIView *textView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:textView];
    
    UILabel *textLabel = [CRCommonViews createTitleLabelWithText:self.textTitle textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize12)];
    [textView addSubview:textLabel];
    
    [textView addSubview:self.textCountLabel];
    [textView addSubview:self.inputText];
    [textView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(88);
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
    }];
    
    [textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(textView);
        make.top.equalTo(textView).offset(24);
    }];
    [self.textCountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(textView);
        make.top.equalTo(textView).offset(24);
    }];
    [self.inputText mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(textView);
        make.top.equalTo(textLabel.mas_bottom).offset(8);
    }];
    
    UIView *lineView2 = [CRCommonViews createLineViewWithBgColor:Color_Theme_131F27_4];
    [self.view addSubview:lineView2];
    [lineView2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(1);
        make.top.equalTo(textView.mas_bottom);
        make.left.right.equalTo(textView);
    }];
    
    UIButton *confirmBtn = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"confirm"] titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Clear];
    [self.view addSubview:confirmBtn];
    [confirmBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(68);
        make.left.right.equalTo(self.view).inset(20);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
}

#pragma mark - System Delegate
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string
{
    return YES;
}

#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UITextField*)inputText
{
    if (!_inputText) {
        _inputText = [[UITextField alloc] initWithFrame:CGRectZero];
        _inputText.text = self.text;
        _inputText.delegate = self;
        _inputText.textColor = Color_Theme_131F27;
        _inputText.font = PoppinsFontRegular(FontSize16);
        [_inputText setAttributedPlaceholder:[[NSAttributedString alloc]initWithString: [[WPLanguageUtil sharedManager] localizedStringForKey:@"normalPlaceholder"] attributes:@{NSForegroundColorAttributeName:Color_Theme_131F27_40,NSFontAttributeName:PoppinsFontRegular(FontSize16)}]];
        _inputText.textAlignment = NSTextAlignmentLeft;
    }
    return _inputText;
}

- (UILabel*)textCountLabel
{
    if (!_textCountLabel) {
        _textCountLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _textCountLabel.text = [NSString stringWithFormat:@"0/%ld", self.textLength];
        _textCountLabel.textColor = Color_Theme_131F27_40;
        _textCountLabel.font = PoppinsFontRegular(FontSize12);
    }
    return _textCountLabel;
}

@end
