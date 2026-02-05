//
//  CRUserInfoVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/26.
//

#import "CRUserInfoVC.h"
#import "CRCommonViews.h"
#import "CRUserInfoModel.h"
#import "CRUserApiManager.h"
@interface CRUserInfoVC ()<UITextFieldDelegate>
{
    NSString *_avatar;
}
@property(nonatomic, strong)UIImageView *avatarImgv;
@property(nonatomic, strong)UITextField *nickNameText;
@property(nonatomic, strong)UILabel *textCountLabel;
@end

@implementation CRUserInfoVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = @"Personal Information";
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIView *avatarView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:avatarView];
    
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
    
    UIButton *confirmBtn = [CRCommonViews createOpButtonWithTitle:NSLocalizedString(@"confirm", nil) titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Clear];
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
    return YES;
}

#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)confirmClick
{
    if (!WPStrIsNotEmpty(self.nickNameText.text)) {
        [MBProgressHUD showTips: NSLocalizedString(@"enterYourNickName", nil)];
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
            [MBProgressHUD showTips:NSLocalizedString(@"update", nil)];
            [self.navigationController popViewControllerAnimated:YES];
        }
    }];
}

#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)avatarImgv
{
    if (!_avatarImgv) {
        _avatarImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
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
        [_nickNameText setAttributedPlaceholder:[[NSAttributedString alloc]initWithString:NSLocalizedString(@"enterYourNickName", nil) attributes:@{NSForegroundColorAttributeName:Color_Theme_131F27_40,NSFontAttributeName:PoppinsFontRegular(FontSize16)}]];
        _nickNameText.textAlignment = NSTextAlignmentLeft;
        if (WPStrIsNotEmpty(self.model.NiciName)) {
            _nickNameText.text = self.model.NiciName;
        }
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
