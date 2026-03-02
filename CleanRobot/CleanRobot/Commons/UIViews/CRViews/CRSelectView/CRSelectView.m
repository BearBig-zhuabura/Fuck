//
//  CRSelectView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/16.
//

#import "CRSelectView.h"

@interface CRSelectView()
@property(nonatomic, strong)UILabel *textLabel;
@end

@implementation CRSelectView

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
    UIView *view = [[UIView alloc] init];
    view.backgroundColor = Color_White;
    view.layer.cornerRadius = 32.f;
    view.layer.masksToBounds = YES;
    [self addSubview:view];
    [view mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.bottom.equalTo(self);
    }];
    
    UIImageView *iconImgv = [[UIImageView alloc] initWithImage:Image(@"region")];
    [view addSubview:iconImgv];
    
    [iconImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(24);
        make.height.offset(24);
        make.left.equalTo(view).offset(20);
        make.centerY.equalTo(view.mas_centerY);
    }];

    [view addSubview:self.textLabel];
    [self.textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(iconImgv.mas_right).offset(8);
        make.centerY.equalTo(view.mas_centerY);
    }];
    
    UIImageView *rightImgv = [[UIImageView alloc] initWithImage:Image(@"right_arrow")];
    [view addSubview:rightImgv];
    [rightImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.offset(24);
        make.height.offset(24);
        make.right.equalTo(view).offset(-20);
        make.centerY.equalTo(view.mas_centerY);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithText:(NSString*)text
{
    if ([text isEqualToString:@""]) {
        self.textLabel.text = [[WPLanguageUtil sharedManager] localizedStringForKey:@"selectCountryRegion"];
        self.textLabel.textColor = Color_Theme_131F27_40;
        self.textLabel.font = PoppinsFontRegular(FontSize16);
    }else{
        self.textLabel.text = text;
        self.textLabel.textColor = Color_Theme_131F27;
        self.textLabel.font = PoppinsFontRegular(FontSize16);
    }
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UILabel*)textLabel
{
    if (!_textLabel) {
        _textLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _textLabel.textColor = Color_Theme_131F27;
        _textLabel.font = PoppinsFontRegular(FontSize16);
    }
    return _textLabel;
}


@end
