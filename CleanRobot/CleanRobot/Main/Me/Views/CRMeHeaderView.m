//
//  CRMeHeaderView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import "CRMeHeaderView.h"
#import "CRCommonViews.h"
#import "CRUserInfoModel.h"
@interface CRMeHeaderView()
@property (nonatomic, strong) UIImageView *avatarImgv;
@property (nonatomic, strong) UILabel *nickLabel;
@property (nonatomic, strong) UILabel *accountLabel;
@property (nonatomic, strong) UILabel *idLabel;

@end

@implementation CRMeHeaderView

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
    UIView *avatarView = [[UIView alloc] initWithFrame:CGRectZero];
    [self addSubview:avatarView];
    
    UIButton *editBtn = [CRCommonViews createCircleBtnWithIcon:@"edit" bgColor:Color_Clear radius:0];
    [editBtn addTarget:self action:@selector(editClick) forControlEvents:UIControlEventTouchUpInside];
    [avatarView addSubview:self.avatarImgv];
    [avatarView addSubview:editBtn];
    [self addSubview:self.nickLabel];
    [self addSubview:self.accountLabel];
    [self addSubview:self.idLabel];
    
    [avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(88);
        make.top.equalTo(self);
        make.centerX.equalTo(self);
    }];
    [self.avatarImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(58);
        make.top.equalTo(avatarView).offset(17);
        make.centerX.equalTo(avatarView);
    }];
    
    [editBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.right.equalTo(avatarView).offset(-4);
        make.bottom.equalTo(avatarView).offset(-4);
    }];
    
    [self.nickLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(avatarView.mas_bottom).offset(8);
        make.left.right.equalTo(self).inset(20);
    }];
    [self.accountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nickLabel.mas_bottom).offset(4);
        make.left.right.equalTo(self).inset(20);
    }];
    [self.idLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.accountLabel.mas_bottom).offset(4);
        make.left.right.equalTo(self).inset(20);
        make.bottom.equalTo(self);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)editClick
{
    WPLog(@"点击了编辑");
    if ([self.delegate respondsToSelector:@selector(crMeHeaderViewDelegateWithEditClick)]) {
        [self.delegate crMeHeaderViewDelegateWithEditClick];
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithModel:(CRUserInfoModel*)model
{
    if (WPStrIsNotEmpty(model.HeadImage)) {
        [self.avatarImgv sd_setImageWithURL:ImageURL(model.HeadImage) placeholderImage:Image(@"avatar")];
    }
    self.nickLabel.text = WPStrIsNotEmpty(model.NiciName)?model.NiciName:@"NickName";
    self.accountLabel.text = model.Email;
    self.idLabel.text = WPStringConnect(@"ID：",model.UserCode);
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)avatarImgv
{
    if (!_avatarImgv) {
        _avatarImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
        _avatarImgv.layer.cornerRadius = 29.f;
        _avatarImgv.layer.masksToBounds = YES;
        _avatarImgv.image = Image(@"avatar");
    }
    return _avatarImgv;
}

- (UILabel*)nickLabel
{
    if (!_nickLabel) {
        _nickLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _nickLabel.text = @"NickName";
        _nickLabel.textColor = Color_Theme_131F27;
        _nickLabel.textAlignment = NSTextAlignmentCenter;
        _nickLabel.font = PoppinsFontRegular(FontSize28);
    }
    return _nickLabel;
}

- (UILabel*)accountLabel
{
    if (!_accountLabel) {
        _accountLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _accountLabel.text = @"example@xxx.com";
        _accountLabel.textColor = Color_Theme_131F27_40;
        _accountLabel.textAlignment = NSTextAlignmentCenter;
        _accountLabel.font = PoppinsFontRegular(FontSize14);
    }
    return _accountLabel;
}

- (UILabel*)idLabel
{
    if (!_idLabel) {
        _idLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _idLabel.text = @"ID:DXSANDBQEFQH";
        _idLabel.textColor = Color_Theme_131F27_40;
        _idLabel.textAlignment = NSTextAlignmentCenter;
        _idLabel.font = PoppinsFontRegular(FontSize12);
    }
    return _idLabel;
}


@end
