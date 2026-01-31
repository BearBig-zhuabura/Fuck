//
//  CRDeviceItemCell.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/18.
//

#import "CRDeviceItemCell.h"

@interface CRDeviceItemCell ()
@property (nonatomic, strong) UIImageView *dImgv;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIImageView *selectedImgv;
@end

@implementation CRDeviceItemCell

#pragma mark - Life Cycle

static NSString * const kCellID = @"CRDeviceItemCell";

+ (instancetype)cellWithTableView:(UITableView *)tableView
{
    CRDeviceItemCell *cell = [tableView dequeueReusableCellWithIdentifier:kCellID];
    if (!cell) {
        cell = [[CRDeviceItemCell alloc] initWithStyle:0 reuseIdentifier:kCellID];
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
    
    [cView addSubview:self.dImgv];
    [cView addSubview:self.titleLabel];
    [cView addSubview:self.selectedImgv];
    
    [cView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView).offset(12);
        make.left.equalTo(self.contentView).offset(20);
        make.right.equalTo(self.contentView).offset(-20);
        make.bottom.equalTo(self.contentView);
    }];
    
    [self.selectedImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(cView).offset(-12);
        make.top.equalTo(cView).offset(12);
        make.width.height.offset(40);
    }];
    
    [self.dImgv mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(cView).offset(32);
        make.width.height.offset(80);
        make.centerX.equalTo(cView.mas_centerX);
    }];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.dImgv.mas_bottom).offset(8);
        make.bottom.equalTo(cView).offset(-32);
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

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath title:(NSString*)title selDeviceId:(NSString*)selDeviceId ids:(NSString*)ids
{
    self.titleLabel.text = title;
    self.selectedImgv.hidden = ![selDeviceId isEqualToString:ids];
}
#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIImageView*)dImgv
{
    if (!_dImgv) {
        _dImgv = [[UIImageView alloc] initWithFrame:CGRectZero];
        _dImgv.image = [UIImage imageNamed:@"robot1"];
    }
    return _dImgv;
}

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
        _titleLabel.font = PoppinsFontMedium(FontSize16);
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

@end
