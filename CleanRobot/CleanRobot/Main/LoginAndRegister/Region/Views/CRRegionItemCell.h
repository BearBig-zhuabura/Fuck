//
//  CRRegionItemCell.h
//  Weapon
//
//  Created by weaponChen on 2026/1/13.
//

#import <UIKit/UIKit.h>
@class CRRegionItemModel;
@interface CRRegionItemCell : UITableViewCell

+ (instancetype)cellWithTableView:(UITableView *)tableView;

+ (CGFloat)cellHeight;
+ (CGFloat)selCellHeight;

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath selRegionId:(NSInteger)selRegionId data:(CRRegionItemModel*)model;
@end
