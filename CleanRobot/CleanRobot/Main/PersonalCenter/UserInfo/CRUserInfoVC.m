//
//  CRUserInfoVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/26.
//

#import "CRUserInfoVC.h"
#import "CRCommonViews.h"
#import "CRUserInfoModel.h"
#import "WPImagePickerUtil.h"
#import "CRUserApiManager.h"
#import "CRCommonApiManager.h"
@interface CRUserInfoVC ()<UITextFieldDelegate>
{
    NSString *_avatar;
}
@property(nonatomic, strong)UIImageView *avatarImgv;
@property(nonatomic, strong)UITextField *nickNameText;
@property(nonatomic, strong)UILabel *textCountLabel;
@property(nonatomic, assign)BOOL calculateByByte;
@end

@implementation CRUserInfoVC



#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager] localizedStringForKey:@"personalinfo"];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIView *avatarView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:avatarView];
    avatarView.userInteractionEnabled = YES;
    [avatarView addGestureRecognizer: [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(selectImage)]];
    
    UILabel *avatarLabel = [CRCommonViews createTitleLabelWithText:@"Avatar" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
    [avatarView addSubview:avatarLabel];
    
    UIImageView *rightImgv = [[UIImageView alloc] initWithImage:Image(@"right_arrow")];
    [avatarView addSubview:rightImgv];
    
    [avatarView addSubview:self.avatarImgv];
    
    [avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(80);
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
    }];
    
    [avatarLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(avatarView);
        make.centerY.equalTo(avatarView);
    }];
    
    [rightImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.right.equalTo(avatarView);
        make.centerY.equalTo(avatarView);
    }];
    [self.avatarImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(40);
        make.right.equalTo(rightImgv.mas_left).offset(-10);
        make.centerY.equalTo(avatarView);
    }];
    
    UIView *lineView1 = [CRCommonViews createLineViewWithBgColor:Color_Theme_131F27_4];
    [self.view addSubview:lineView1];
    [lineView1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(1);
        make.top.equalTo(avatarView.mas_bottom);
        make.left.right.equalTo(avatarView);
    }];
    
    UIView *nickView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:nickView];
    
    UILabel *nickLabel = [CRCommonViews createTitleLabelWithText:@"Nickname" textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize12)];
    [nickView addSubview:nickLabel];
    
    [nickView addSubview:self.textCountLabel];
    [nickView addSubview:self.nickNameText];
    [nickView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(88);
        make.left.right.equalTo(self.view).inset(20);
        make.top.equalTo(lineView1.mas_bottom);
    }];
    
    [nickLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(nickView);
        make.top.equalTo(nickView).offset(24);
    }];
    [self.textCountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(nickView);
        make.top.equalTo(nickView).offset(24);
    }];
    [self.nickNameText mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(nickView);
        make.top.equalTo(nickLabel.mas_bottom).offset(8);
    }];
    
    UIView *lineView2 = [CRCommonViews createLineViewWithBgColor:Color_Theme_131F27_4];
    [self.view addSubview:lineView2];
    [lineView2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(1);
        make.top.equalTo(nickView.mas_bottom);
        make.left.right.equalTo(nickView);
    }];
    
    UIButton *confirmBtn = [CRCommonViews createOpButtonWithTitle: [[WPLanguageUtil sharedManager] localizedStringForKey:@"confirm"] titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Clear];
    [confirmBtn addTarget:self action:@selector(confirmClick) forControlEvents:UIControlEventTouchUpInside];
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
    //获取当前输入框内容 + 即将输入的内容
    NSString *newText = [textField.text stringByReplacingCharactersInRange:range withString:string];
    
    //计算长度（区分字符/字节）
    NSInteger currentLength = 0;
    if (self.calculateByByte) {
        // 按字节计算（中文占2字节，英文/数字占1字节）
        currentLength = [newText lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
    } else {
        // 按字符数计算（所有字符占1位，包含Emoji/中文）
        currentLength = newText.length;
    }
    
    [self updateCountLabelWithText:newText];
    
    //限制长度（超出则返回NO，禁止输入）
    BOOL canInput = currentLength <= 30;
    
    return canInput;
}

- (BOOL)textFieldShouldClear:(UITextField *)textField
{
    return YES; // 允许清空
}

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    [self updateCountLabelWithText:textField.text];
}

#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)selectImage
{
    [[WPImagePickerUtil sharedInstance] showImagePickerSheetFromViewController:self type:WPImagePickerTypeBoth completion:^(UIImage * _Nullable image, NSError * _Nullable error) {
        if (image) {
            [self uploadImages:image];
        }
    }];
}

- (void)confirmClick
{
    if (!WPStrIsNotEmpty(self.nickNameText.text)) {
        [MBProgressHUD showTips: [[WPLanguageUtil sharedManager] localizedStringForKey:@"enterYourNickName"]];
        return;
    }
    
    [self updateUserInfo];
}

#pragma mark - Network Requests
- (void)updateUserInfo
{
    NSDictionary *params = @{
        @"Email": self.model.Email,
        @"Name": self.nickNameText.text,
        @"CountryID": @(self.model.CountryID),
        @"HeadImage": _avatar
      };
    
    [CRUserApiManager doUpdateUserInfoWithParameters:params result:^(NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            [MBProgressHUD showTips: [[WPLanguageUtil sharedManager] localizedStringForKey:@"updateSuccess"]];
            [self.navigationController popViewControllerAnimated:YES];
        }
    }];
}

- (void)uploadImages:(UIImage*)image
{
    NSMutableArray *imageArr= [NSMutableArray array];
    [imageArr addObject:image];
    [CRCommonApiManager doUploadFileWithParameters:@{} images:imageArr videos:@[] fileName:@"userAvatar" result:^(NSDictionary * _Nonnull data, NSString * _Nonnull resultCode) {
        if ([resultCode isEqualToString:@"1"]) {
            self->_avatar = data[@"url"];
            self.avatarImgv.image = image;
        }
    }];
}

#pragma mark - Public Methods


#pragma mark - Private Methods
- (NSInteger)calculateLengthOfString:(NSString *)string
{
    if (!string || string.length == 0) {
        return 0;
    }
    // 按字节统计（中文占2字节，英文/数字占1字节）
    if (self.calculateByByte) {
        return [string lengthOfBytesUsingEncoding:NSUTF8StringEncoding];
    }
    // 按字符统计（所有字符算1个，包含Emoji/中文）
    return string.length;
}

/**
 更新字数统计标签
 @param text 输入框当前内容
 */
- (void)updateCountLabelWithText:(NSString *)text
{
    NSInteger currentLength = [self calculateLengthOfString:text];
    // 显示格式：已输入/最大长度（如 5/10）
    self.textCountLabel.text = [NSString stringWithFormat:@"%ld/30",
                           (long)currentLength];
}

#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)avatarImgv
{
    if (!_avatarImgv) {
        _avatarImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
        _avatarImgv.layer.cornerRadius = 20.f;
        _avatarImgv.layer.masksToBounds = YES;
        if (WPStrIsNotEmpty(self.model.HeadImage)) {
            [_avatarImgv sd_setImageWithURL:ImageURL(self.model.HeadImage) placeholderImage:Image(@"avatar")];
            _avatar = self.model.HeadImage;
        }else{
            _avatarImgv.image =Image(@"avatar");
            _avatar = @"";
        }
    }
    return _avatarImgv;
}

- (UITextField*)nickNameText
{
    if (!_nickNameText) {
        _nickNameText = [[UITextField alloc] initWithFrame:CGRectZero];
        _nickNameText.delegate = self;
        _nickNameText.textColor = Color_Theme_131F27;
        _nickNameText.font = PoppinsFontRegular(FontSize16);
        [_nickNameText setAttributedPlaceholder:[[NSAttributedString alloc]initWithString:[[WPLanguageUtil sharedManager] localizedStringForKey:@"enterYourNickName"] attributes:@{NSForegroundColorAttributeName:Color_Theme_131F27_40,NSFontAttributeName:PoppinsFontRegular(FontSize16)}]];
        _nickNameText.textAlignment = NSTextAlignmentLeft;
        if (WPStrIsNotEmpty(self.model.NiciName)) {
            _nickNameText.text = self.model.NiciName;
        }
        self.calculateByByte = YES;
    }
    return _nickNameText;
}

- (UILabel*)textCountLabel
{
    if (!_textCountLabel) {
        _textCountLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _textCountLabel.text = @"0/30";
        _textCountLabel.textColor = Color_Theme_131F27_40;
        _textCountLabel.font = PoppinsFontRegular(FontSize12);
        if (WPStrIsNotEmpty(self.model.NiciName)) {
            _textCountLabel.text = [NSString stringWithFormat:@"%ld/30",self.model.NiciName.length];
        }
    }
    return _textCountLabel;
}

@end
