//
//  CRDeviceBaseInfoItemCell.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import "CRDeviceBaseInfoItemCell.h"
#import "CRCommonViews.h"
@interface CRDeviceBaseInfoItemCell ()
@property(nonatomic, strong)UILabel *nameLabel;
@property(nonatomic, strong)UILabel *descLabel;
@end

@implementation CRDeviceBaseInfoItemCell

#pragma mark - Life Cycle

static NSString * const kCellID = @"CRDeviceBaseInfoItemCell";

+ (instancetype)cellWithTableView:(UITableView *)tableView
{
    CRDeviceBaseInfoItemCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellID];
    if (!cell) {
        cell = [[CRDeviceBaseInfoItemCell alloc] initWithStyle:0 reuseIdentifier:kCellID];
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
    self.backgroundColor =Color_Clear;
    UIView *cView = [[UIView alloc]initWithFrame:CGRectZero];
    cView.backgroundColor = Color_White;
    cView.layer.cornerRadius = 20.f;
    cView.layer.masksToBounds = YES;
    [self.contentView addSubview:cView];
    
    [cView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView).offset(12);
        make.left.equalTo(self.contentView).offset(20);
        make.right.equalTo(self.contentView).offset(-20);
        make.bottom.equalTo(self.contentView);
    }];
    
    UIButton *copyBtn = [CRCommonViews createBtnWithIcon:@"copy" selectIcon:@"copy"];
    
    [cView addSubview:self.nameLabel];
    [cView addSubview:self.descLabel];
    [cView addSubview:copyBtn];
    
    [copyBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.offset(24);
        make.top.equalTo(cView).offset(16);
        make.right.equalTo(cView).offset(-16);
    }];
    
    [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(cView).offset(16);
        make.left.equalTo(cView).offset(16);
        make.right.equalTo(copyBtn.mas_left).offset(-10);
    }];
    
    [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nameLabel.mas_bottom).offset(8);
        make.left.right.equalTo(self.nameLabel);
        make.bottom.equalTo(cView).offset(-16);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network requests


#pragma mark - Public Methods
+ (CGFloat)cellHeight
{
    return 86;
}

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath
{
    
}
#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UILabel*)nameLabel
{
    if (!_nameLabel) {
        _nameLabel = [CRCommonViews createTitleLabelWithText:@"Serial Number" textColor:Color_Theme_131F27 textFont:PoppinsFontRegular(FontSize16)];
    }
    return _nameLabel;
}

- (UILabel*)descLabel
{
    if (!_descLabel) {
        _descLabel = [CRCommonViews createDescLabelWithText:@"xxxxxxxxxxxxx" textColor:Color_Theme_131F27_40 textFont:PoppinsFontRegular(FontSize14)];
    }
    return _descLabel;
}


@end
