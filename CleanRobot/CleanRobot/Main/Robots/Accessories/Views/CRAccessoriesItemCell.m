//
//  CRAccessoriesItemCell.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/3.
//

#import "CRAccessoriesItemCell.h"
#import "CRCommonViews.h"
@interface CRAccessoriesItemCell ()
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *connectBtn;
@property (nonatomic, strong) UIImageView *itemImgv;
@property (nonatomic, strong) UILabel *itemLabel;
@end

@implementation CRAccessoriesItemCell

#pragma mark - Life Cycle

static NSString * const kCellID = @"CRAccessoriesItemCell";

+ (instancetype)cellWithTableView:(UITableView *)tableView
{
    CRAccessoriesItemCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellID];
    if (!cell) {
        cell = [[CRAccessoriesItemCell alloc] initWithStyle:0 reuseIdentifier:kCellID];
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
    UIView *cView = [[UIView alloc]initWithFrame:CGRectZero];
    cView.backgroundColor = Color_White;
    cView.layer.cornerRadius = 16.f;
    cView.layer.masksToBounds = YES;
    [self.contentView addSubview:cView];
    
    [cView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView);
        make.left.equalTo(self.contentView).offset(20);
        make.right.equalTo(self.contentView).offset(-20);
        make.bottom.equalTo(self.contentView).offset(-12);
    }];
    
    [cView addSubview:self.statusLabel];
    [cView addSubview:self.connectBtn];
    [cView addSubview:self.itemImgv];
    [cView addSubview:self.itemLabel];
    
    [self.statusLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(cView).offset(20);
        make.width.offset(80);
    }];
    
    [self.connectBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(cView).offset(-20);
        make.top.equalTo(cView).offset(20);
        make.width.offset(110);
        make.height.offset(32);
    }];
    
    [self.itemImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(cView);
        make.top.equalTo(self.connectBtn.mas_bottom);
        make.width.height.offset(80);
    }];
    
    [self.itemLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.itemImgv.mas_bottom);
        make.centerX.equalTo(cView);
        make.left.right.equalTo(cView).inset(20);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network requests


#pragma mark - Public Methods
+ (CGFloat)cellHeight
{
    return 170 + 12;
}

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath data:(NSDictionary *)data
{
    
}
#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UILabel*)statusLabel
{
    if (!_statusLabel) {
        _statusLabel = [CRCommonViews createDescLabelWithText:@"Successful" textColor:Color_Theme_FF4433 textFont:PoppinsFontRegular(FontSize14)];
    }
    return _statusLabel;
}

- (UIButton*)connectBtn
{
    if (!_connectBtn) {
        _connectBtn = [CRCommonViews createOpButtonWithTitle:@"Disconnect" titleColor:Color_Theme_131F27 titleFont:PoppinsFontRegular(FontSize14) bgColor:Color_Theme_CFE9EF radius:16.f borderWidth:0 borderColor:Color_Clear];
    }
    return _connectBtn;
}

- (UIImageView*)itemImgv
{
    if (!_itemImgv) {
        _itemImgv = [[UIImageView alloc] initWithImage:Image(@"robot1")];
    }
    return _itemImgv;
}

- (UILabel*)itemLabel
{
    if (!_itemLabel) {
        _itemLabel = [CRCommonViews createDescLabelWithText:@"BluetaniX HydriX 2S" textColor:Color_Theme_131F27 textFont:PoppinsFontMedium(FontSize16)];
        _itemLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _itemLabel;
}

@end
