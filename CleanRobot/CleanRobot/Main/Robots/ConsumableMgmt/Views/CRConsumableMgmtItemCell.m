//
//  CRConsumableMgmtItemCell.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/3.
//

#import "CRConsumableMgmtItemCell.h"
#import "CRCommonViews.h"
@interface CRConsumableMgmtItemCell ()
@property(nonatomic, strong)UIImageView *itemImgv;
@property(nonatomic, strong)UILabel *nameLabel;
@property(nonatomic, strong)UILabel *leftLabel;
//@property(nonatomic, strong)UIProgressView *progressView;
@property(nonatomic, strong)UIButton *expBtn;
@property(nonatomic, strong)UIView *bView;
@property(nonatomic, strong)NSIndexPath *indexPath;
@end

@implementation CRConsumableMgmtItemCell

#pragma mark - Life Cycle

static NSString * const kCellID = @"CRConsumableMgmtItemCell";

+ (instancetype)cellWithTableView:(UITableView *)tableView
{
    CRConsumableMgmtItemCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellID];
    if (!cell) {
        cell = [[CRConsumableMgmtItemCell alloc] initWithStyle:0 reuseIdentifier:kCellID];
    }
    return cell;
}


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    self.backgroundColor = Color_Clear;
    self.contentView.backgroundColor = Color_White;
    self.contentView.layer.cornerRadius = 16.f;
    self.contentView.layer.masksToBounds = YES;
    UIView *topView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.contentView addSubview:topView];
    [topView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(80);
        make.left.top.right.equalTo(self.contentView);
    }];
    
    self.expBtn = [CRCommonViews createBtnWithIcon:@"down_arrow" selectIcon:@"up_arrow"];
    [self.expBtn addTarget:self action:@selector(expClick:) forControlEvents:UIControlEventTouchUpInside];
    
    [topView addSubview:self.itemImgv];
    [topView addSubview:self.nameLabel];
    [topView addSubview:self.leftLabel];
//    [topView addSubview:self.progressView];
    [topView addSubview:self.expBtn];
    
    [self.itemImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(64);
        make.left.equalTo(topView).offset(16);
        make.centerY.equalTo(topView);
    }];
    
    [self.expBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.right.equalTo(topView).offset(-16);
        make.centerY.equalTo(topView);
    }];
    
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.itemImgv.mas_right).offset(8);
        make.top.equalTo(topView).offset(16);
        make.width.offset(180);
    }];
    
    [self.leftLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLabel);
        make.top.equalTo(self.nameLabel.mas_bottom).offset(2);
        make.width.offset(180);
    }];
    
//    [self.progressView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.nameLabel);
//        make.top.equalTo(self.leftLabel.mas_bottom).offset(4);
//        make.width.offset(180);
//        make.height.offset(5);
//    }];
    
    [self.contentView addSubview:self.bView];
    [self.bView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.contentView);
        make.top.equalTo(topView.mas_bottom);
        make.height.offset(280);
    }];
    
    UIView *lineView = [CRCommonViews createLineViewWithBgColor:Color_Theme_131F27_4];
    [self.bView addSubview:lineView];
    [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.offset(1);
        make.top.left.right.equalTo(self.bView);
    }];
    
    UIButton *replacedBtn = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager] localizedStringForKey:@"replaced"] titleColor:Color_Theme_131F27 titleFont:PoppinsFontRegular(FontSize14) bgColor:Color_White radius:20.f borderWidth:1.f borderColor:Color_Theme_131F27];
    [replacedBtn addTarget:self action:@selector(replaceClick) forControlEvents:UIControlEventTouchUpInside];
    [self.bView addSubview:replacedBtn];
    [replacedBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.bView).inset(20);
        make.bottom.equalTo(self.bView).offset(-16);
        make.height.offset(40);
    }];
}


- (void)setItemsViewWithItems:(NSArray*)items
{
    if (items.count == 0) {
        return;
    }
    for (int i = 0; i<items.count; i++) {
        NSDictionary *item = items[i];
        UIView *view = [CRCommonViews createCircleViewWithBgColor:Color_White radius:0.f];
        view.frame = CGRectMake(20, i*69 + 1, Screen_W-40, 69);
        [self.bView addSubview:view];
        
        UILabel *titleLabel = [CRCommonViews createTitleLabelWithText:[[WPLanguageUtil sharedManager]localizedStringForKey:item[@"title"]] textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize16)];
        [view addSubview:titleLabel];
        [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(view).inset(16);
            make.top.equalTo(view).offset(8);
        }];
        NSNumber *tag = item[@"tag"];
        UILabel *descLabel = [CRCommonViews createTitleLabelWithText: [tag isEqual:@(0)]?[[WPLanguageUtil sharedManager]localizedStringForKey:item[@"val"]]: item[@"val"] textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize14)];
        [view addSubview:descLabel];
        [descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(titleLabel);
            make.top.equalTo(titleLabel.mas_bottom).offset(4);
        }];
        if (i<items.count-1) {
            UIView *lineView = [CRCommonViews createLineViewWithBgColor:Color_Theme_131F27_4];
            [self.bView addSubview:lineView];
            [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.height.offset(1);
                make.left.right.equalTo(view);
                make.top.equalTo(descLabel.mas_bottom).offset(12);
            }];
        }
    }
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response

- (void)expClick:(UIButton*)sender
{
    if ([self.delegate respondsToSelector:@selector(crConsumableMgmtItemCellDelegateWithExpClick:)]) {
        [self.delegate crConsumableMgmtItemCellDelegateWithExpClick: self.indexPath];
    }
}

- (void)replaceClick
{
    if ([self.delegate respondsToSelector:@selector(crConsumableMgmtItemCellDelegateWithReplaceClick:)]) {
        [self.delegate crConsumableMgmtItemCellDelegateWithReplaceClick: self.indexPath];
    }
}

#pragma mark - Network requests


#pragma mark - Public Methods
+ (CGFloat)cellHeight
{
    return 80;
}

+ (CGFloat)selectedCellHeight
{
    return 360;
}

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath data:(NSDictionary*)data selectValue:(NSInteger)selectValue
{
    self.indexPath = indexPath;
    self.itemImgv.image = Image(data[@"icon"]?:@"robot1");
    self.nameLabel.text = [[WPLanguageUtil sharedManager]localizedStringForKey:data[@"title"]];
    self.leftLabel.text = [NSString stringWithFormat:@"%@%@H", [[WPLanguageUtil sharedManager]localizedStringForKey:@"left"], data[@"left"]];
    
    CGFloat left = [data[@"left"] floatValue];
    if (left < 20) {
        self.leftLabel.textColor = Color_Theme_FF4433;
    }else{
        self.leftLabel.textColor = Color_Theme_131F27;
    }
//    self.progressView.progress = left/100;
    NSNumber *value = data[@"value"];
    self.expBtn.selected = (value.integerValue == selectValue);
    if (self.expBtn.selected) {
        self.bView.hidden = NO;
        [self setItemsViewWithItems:data[@"items"]];
    }
    
}
#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)itemImgv
{
    if (!_itemImgv) {
        _itemImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
    }
    return _itemImgv;
}

- (UILabel*)nameLabel
{
    if (!_nameLabel) {
        _nameLabel = [CRCommonViews createTitleLabelWithText:@"-" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
        _nameLabel.numberOfLines = 0;
    }
    return _nameLabel;
}

- (UILabel*)leftLabel
{
    if (!_leftLabel) {
        _leftLabel = [CRCommonViews createDescLabelWithText:@"-" textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize14)];
    }
    return _leftLabel;
}

//- (UIProgressView*)progressView
//{
//    if (!_progressView) {
//        _progressView = [[UIProgressView alloc] initWithFrame:CGRectZero];
//        _progressView.progressTintColor = Color_Theme_CFE9EF;
//        _progressView.trackTintColor = Color_Theme_131F27_10;
//    }
//    return _progressView;
//}

- (UIView*)bView
{
    if (!_bView) {
        _bView = [[UIView alloc]initWithFrame:CGRectZero];
        _bView.hidden = YES;
    }
    return _bView;
}

@end
