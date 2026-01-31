//
//  CRRegionItemCell.m
//  Weapon
//
//  Created by weaponChen on 2026/1/13.
//

#import "CRRegionItemCell.h"
#import "CRRegionItemModel.h"

@interface CRRegionItemCell ()
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIImageView *selectedImgv;
@end

@implementation CRRegionItemCell

#pragma mark - Life Cycle

static NSString * const kCellID = @"CRRegionItemCell";

+ (instancetype)cellWithTableView:(UITableView *)tableView
{
    CRRegionItemCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellID];
    if (!cell) {
        cell = [[CRRegionItemCell alloc] initWithStyle:0 reuseIdentifier:kCellID];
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
    
    [cView addSubview:self.titleLabel];
    [cView addSubview:self.selectedImgv];
    
    [cView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView).offset(12);
        make.left.equalTo(self.contentView).offset(20);
        make.right.equalTo(self.contentView).offset(-20);
        make.bottom.equalTo(self.contentView);
    }];
    
    [self.selectedImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(cView).offset(-16);
        make.width.height.offset(40);
        make.centerY.equalTo(cView.mas_centerY);
    }];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(cView).offset(16);
        make.centerY.equalTo(cView.mas_centerY);
    }];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network requests


#pragma mark - Public Methods
+ (CGFloat)cellHeight
{
    return 64;
}

+ (CGFloat)selCellHeight
{
    return 80;
}

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath selRegionId:(NSInteger)selRegionId data:(CRRegionItemModel*)model
{
    self.titleLabel.text = model.CountryNameEn;
    self.selectedImgv.hidden = selRegionId!=model.ID;
    
}
#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)selectedImgv
{
    if (!_selectedImgv) {
        _selectedImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
        _selectedImgv.image = [UIImage imageNamed:@"selected"];
        _selectedImgv.hidden = YES;
    }
    return _selectedImgv;
}

- (UILabel*)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc]initWithFrame:CGRectZero];
        _titleLabel.textColor = Color_Theme_131F27;
        _titleLabel.font = PoppinsFontRegular(FontSize16);
        _titleLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _titleLabel;
}

@end
