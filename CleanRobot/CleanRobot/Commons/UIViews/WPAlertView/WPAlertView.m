//
//  WPAlertView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/9.
//

#import "WPAlertView.h"

@interface WPAlertView()

{
    NSInteger _score;
}

@property (nonatomic, strong) UIView *containerView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *messageLabel;
@property (nonatomic, strong) UIStackView *buttonStackView;
@property (nonatomic, strong) UIButton *primaryButton;
@property (nonatomic, strong) UIButton *secondaryButton;


@property (nonatomic, strong) UIStackView *inputStackView;
@property (nonatomic, strong) NSArray<NSString *> *inputTitles;
@property (nonatomic, strong) NSMutableArray<UITextField *> *inputFields;

@property (nonatomic, strong) NSMutableArray *starButtons;
@property (nonatomic, strong) UIStackView *appRatingStackView;

@property (nonatomic, copy) WPAlertButtonAction primaryAction;
@property (nonatomic, copy) WPAlertButtonAction secondaryAction;
@property (nonatomic, copy) WPAlertInputAction primaryInputAction;
@property (nonatomic, copy) WPAlertRatingAction ratingAction;
@end

@implementation WPAlertView

#pragma mark - Life Cycle

#pragma mark - 创建
+ (instancetype)alertWithTitle:(NSString *)title
                       message:(NSString *)message
            primaryButtonTitle:(NSString *)primaryTitle
          secondaryButtonTitle:(NSString *)secondaryTitle
               primaryAction:(WPAlertButtonAction)primaryAction
             secondaryAction:(WPAlertButtonAction)secondaryAction
{
    WPAlertView *alert = [[self alloc] initWithFrame:[UIScreen mainScreen].bounds];
    alert.primaryAction = [primaryAction copy];
    alert.secondaryAction = [secondaryAction copy];
    [alert setupUIWithTitle:title message:message inputTitles:nil isAppRating:YES];
    [alert setupTwoButtonsWithPrimaryTitle:primaryTitle secondaryTitle:secondaryTitle];
    [alert show];
    return alert;
}

+ (instancetype)alertWithTitle:(NSString *)title
                       message:(NSString *)message
                  singleButtonTitle:(NSString *)singleTitle
                      singleAction:(WPAlertButtonAction)singleAction
{
    WPAlertView *alert = [[self alloc] initWithFrame:[UIScreen mainScreen].bounds];
    alert.primaryAction = [singleAction copy];
    [alert setupUIWithTitle:title message:message inputTitles:nil isAppRating:YES];
    [alert setupSingleButtonWithTitle:singleTitle];
    [alert show];
    return alert;
}

+ (instancetype)alertWithTitle:(NSString *)title
                       message:(NSString *)message
                   inputTitles:(NSArray<NSString *> *)inputTitles
            primaryButtonTitle:(NSString *)primaryTitle
               primaryInputAction:(WPAlertInputAction)primaryAction
{
    WPAlertView *alert = [[self alloc] initWithFrame:[UIScreen mainScreen].bounds];
    alert.primaryInputAction = [primaryAction copy];
    alert.inputTitles = inputTitles;
    [alert setupUIWithTitle:title message:message inputTitles:inputTitles isAppRating:YES];
    [alert setupSingleButtonWithTitle:primaryTitle];
    [alert show];
    return alert;
}

+ (instancetype)alertAppRatingWithTitle:(NSString *)title message:(NSString *)message primaryButtonTitle:(NSString *)primaryTitle secondaryButtonTitle:(NSString *)secondaryTitle primaryAction:(WPAlertRatingAction)primaryAction secondaryAction:(WPAlertButtonAction)secondaryAction
{
    WPAlertView *alert = [[self alloc] initWithFrame:[UIScreen mainScreen].bounds];
    alert.ratingAction = [primaryAction copy];
    alert.secondaryAction = [secondaryAction copy];
    [alert setupUIWithTitle:title message:message inputTitles:nil isAppRating:YES];
    [alert setupTwoButtonsWithPrimaryTitle:primaryTitle secondaryTitle:secondaryTitle];
    [alert show];
    return alert;
}

#pragma mark - Layout SubViews
- (void)setupUIWithTitle:(NSString *)title message:(NSString *)message inputTitles:(NSArray<NSString *> *)inputTitles isAppRating:(BOOL)isAppRating
{
    self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
    
    // 容器视图
    self.containerView = [[UIView alloc] init];
    self.containerView.backgroundColor = [UIColor whiteColor];
    self.containerView.layer.cornerRadius = 40.f;
    self.containerView.layer.masksToBounds = YES;
    [self addSubview:self.containerView];
    
    // 标题Label
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.text = title;
    self.titleLabel.font = PoppinsFontSemiBold(FontSize20);
    self.titleLabel.textColor = Color_Theme_131F27;
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    self.titleLabel.numberOfLines = 0;
    [self.containerView addSubview:self.titleLabel];
    
    // 消息Label
    self.messageLabel = [[UILabel alloc] init];
    self.messageLabel.text = message;
    self.messageLabel.font = PoppinsFontRegular(FontSize14);
    self.messageLabel.textColor = Color_Theme_131F27;
    self.messageLabel.textAlignment = NSTextAlignmentCenter;
    self.messageLabel.numberOfLines = 0;
    [self.containerView addSubview:self.messageLabel];
    
    // 输入框容器
    if (inputTitles.count > 0) {
        self.inputStackView = [[UIStackView alloc] init];
        self.inputStackView.axis = UILayoutConstraintAxisVertical;
        self.inputStackView.spacing = 16.0;
        [self.containerView addSubview:self.inputStackView];
        
        // 创建输入框（数量与inputTitles一致）
        self.inputFields = [NSMutableArray array];
        for (NSString *inputTitle in inputTitles) {
            [self addInputItemWithTitle:inputTitle];
        }
    }
    
    if (isAppRating) {
        self.appRatingStackView = [[UIStackView alloc] init];
        [self.containerView addSubview:self.appRatingStackView];
        CGFloat starWidth = 40;
        CGFloat starSpacing = 10;
        CGFloat starTotalWidth = 5 * starWidth + 4 * starSpacing;
        CGFloat starStartX = (Screen_W - 80 - starTotalWidth)/2;
        self.starButtons = [NSMutableArray array];
        for (NSInteger i = 0; i < 5; i++) {
            UIButton *starBtn = [[UIButton alloc] initWithFrame:CGRectMake(starStartX+i*(starWidth + starSpacing), 0, starWidth, starWidth)];
            [starBtn setImage:Image(@"star_normal") forState:UIControlStateNormal];
            [starBtn setImage:Image(@"star_sel") forState:UIControlStateSelected];
            starBtn.tag = i+1;
            [starBtn addTarget:self action:@selector(starButtonClicked:) forControlEvents:UIControlEventTouchUpInside];
            [self.appRatingStackView addSubview:starBtn];
            [self.starButtons addObject:starBtn];
        }
    }
    
    // 按钮容器
    self.buttonStackView = [[UIStackView alloc] init];
    self.buttonStackView.axis = UILayoutConstraintAxisHorizontal;
    self.buttonStackView.distribution = UIStackViewDistributionFillEqually;
    self.buttonStackView.spacing = 16.0;
    [self.containerView addSubview:self.buttonStackView];
    
    // Masonry布局约束
    [self.containerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self);
        make.leading.equalTo(self).offset(20);
        make.trailing.equalTo(self).offset(-20);
    }];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.containerView).offset(32);
        make.leading.equalTo(self.containerView).offset(20);
        make.trailing.equalTo(self.containerView).offset(-20);
    }];
    
    [self.messageLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(12);
        make.leading.equalTo(self.containerView).offset(20);
        make.trailing.equalTo(self.containerView).offset(-20);
    }];
    if (self.inputStackView) {
            // 有输入框：消息Label -> 输入框容器 -> 按钮容器
        [self.inputStackView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.messageLabel.mas_bottom).offset(28);
            make.leading.equalTo(self.containerView).offset(20);
            make.trailing.equalTo(self.containerView).offset(-20);
        }];
        
        [self.buttonStackView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.inputStackView.mas_bottom).offset(28);
            make.leading.equalTo(self.containerView).offset(20);
            make.trailing.equalTo(self.containerView).offset(-20);
            make.bottom.equalTo(self.containerView).offset(-20);
            make.height.mas_equalTo(56);
        }];
    } else if(isAppRating){
        // 评分 消息Label -> 打分 -> 按钮容器
        [self.appRatingStackView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.messageLabel.mas_bottom).offset(20);
            make.leading.equalTo(self.containerView).offset(20);
            make.trailing.equalTo(self.containerView).offset(-20);
            make.height.offset(40);
        }];
        
        [self.buttonStackView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.appRatingStackView.mas_bottom).offset(28);
            make.leading.equalTo(self.containerView).offset(20);
            make.trailing.equalTo(self.containerView).offset(-20);
            make.bottom.equalTo(self.containerView).offset(-20);
            make.height.mas_equalTo(56);
        }];
    }else{
        // 无输入框：消息Label -> 按钮容器
        [self.buttonStackView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.messageLabel.mas_bottom).offset(28);
            make.leading.equalTo(self.containerView).offset(20);
            make.trailing.equalTo(self.containerView).offset(-20);
            make.bottom.equalTo(self.containerView).offset(-20);
            make.height.mas_equalTo(56);
        }];
    }
}

- (UIButton *)createButtonWithTitle:(NSString *)title type:(WPAlertButtonType)type
{
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.layer.cornerRadius = 28.0;
    button.layer.masksToBounds = YES;
    button.titleLabel.font = PoppinsFontRegular(FontSize20);
    
    switch (type) {
        case WPAlertButtonTypePrimary:
            button.backgroundColor = Color_Theme_131F27;
            [button setTitleColor: Color_White forState:UIControlStateNormal];
            break;
        case WPAlertButtonTypeSecondary:
            button.backgroundColor = Color_Theme_131F27_10;
            [button setTitleColor: Color_Theme_131F27 forState:UIControlStateNormal];
            break;
        case WPAlertButtonTypeSingle:
            button.backgroundColor = Color_Theme_131F27;
            [button setTitleColor: Color_White forState:UIControlStateNormal];
            break;
    }
    
    [button setTitle:title forState:UIControlStateNormal];
    return button;
}

- (void)addInputItemWithTitle:(NSString *)title
{
    // 输入项容器（标题+输入框）
    UIView *inputItemView = [[UIView alloc] init];
    
    // 输入框标题Label
    UILabel *inputTitleLabel = [[UILabel alloc] init];
    inputTitleLabel.text = title;
    inputTitleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
    inputTitleLabel.textColor = [UIColor darkGrayColor];
    [inputItemView addSubview:inputTitleLabel];
    
    // 输入框
    UITextField *inputField = [[UITextField alloc] init];
    inputField.borderStyle = UITextBorderStyleRoundedRect;
    inputField.font = [UIFont systemFontOfSize:16];
    // 密码类输入框自动隐藏内容（可根据需求扩展）
    if ([title.lowercaseString containsString:@"password"]) {
        inputField.secureTextEntry = YES;
    }
    [inputItemView addSubview:inputField];
    [self.inputFields addObject:inputField];
    
    // 输入项布局
    [inputTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.leading.trailing.equalTo(inputItemView);
    }];
    
    [inputField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(inputTitleLabel.mas_bottom).offset(4);
        make.leading.trailing.bottom.equalTo(inputItemView);
        make.height.mas_equalTo(40);
    }];
    
    [self.inputStackView addArrangedSubview:inputItemView];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response

// 星级按钮点击事件
- (void)starButtonClicked:(UIButton *)sender
{
    _score = sender.tag;
    // 更新星级显示
    for (NSInteger i = 0; i < self.starButtons.count; i++) {
        UIButton *btn = self.starButtons[i];
        btn.selected = (i < _score);
    }
}

- (void)primaryButtonTapped
{
    if (self.primaryInputAction && self.inputFields.count > 0) {
        // 带输入框：返回输入内容数组
        NSMutableArray<NSString *> *inputContents = [NSMutableArray array];
        for (UITextField *field in self.inputFields) {
            [inputContents addObject:field.text ?: @""];
        }
        self.primaryInputAction(inputContents);
    }else if (self.ratingAction){
        self.ratingAction(_score);
    } else if (self.primaryAction) {
        // 无输入框：原有逻辑
        self.primaryAction();
    }
    [self dismiss];
}

- (void)secondaryButtonTapped
{
    if (self.secondaryAction) {
        self.secondaryAction();
    }
    [self dismiss];
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods
//双按钮
- (void)setupTwoButtonsWithPrimaryTitle:(NSString *)primaryTitle secondaryTitle:(NSString *)secondaryTitle
{
    // 次要按钮（浅色）
    self.secondaryButton = [self createButtonWithTitle:secondaryTitle type:WPAlertButtonTypeSecondary];
    [self.secondaryButton addTarget:self action:@selector(secondaryButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.buttonStackView addArrangedSubview:self.secondaryButton];
    
    // 主要按钮（深色）
    self.primaryButton = [self createButtonWithTitle:primaryTitle type:WPAlertButtonTypePrimary];
    [self.primaryButton addTarget:self action:@selector(primaryButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.buttonStackView addArrangedSubview:self.primaryButton];
}

//单按钮
- (void)setupSingleButtonWithTitle:(NSString *)singleTitle
{
    // 单按钮（深色）
    self.primaryButton = [self createButtonWithTitle:singleTitle type:WPAlertButtonTypeSingle];
    [self.primaryButton addTarget:self action:@selector(primaryButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.buttonStackView addArrangedSubview:self.primaryButton];
}

//显示
- (void)show
{
    UIWindow *keyWindow = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            if (windowScene.windows.count > 0) {
                keyWindow = windowScene.windows.firstObject;
                break;
            }
        }
    }
    [keyWindow addSubview:self];
    
    // 动画显示
    self.containerView.transform = CGAffineTransformMakeScale(0.9, 0.9);
    self.containerView.alpha = 0.0;
    [UIView animateWithDuration:0.25 animations:^{
        self.containerView.transform = CGAffineTransformIdentity;
        self.containerView.alpha = 1.0;
    }];
}

//消失
- (void)dismiss
{
    [UIView animateWithDuration:0.25 animations:^{
        self.containerView.transform = CGAffineTransformMakeScale(0.9, 0.9);
        self.containerView.alpha = 0.0;
        self.alpha = 0.0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview]; // 关闭后自动从父视图移除（销毁）
    }];
}


#pragma mark - Setters


#pragma mark - Getters



@end
