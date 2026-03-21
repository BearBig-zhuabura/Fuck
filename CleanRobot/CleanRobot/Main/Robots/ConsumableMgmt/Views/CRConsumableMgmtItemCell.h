//
//  CRConsumableMgmtItemCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/3.
//

#import <UIKit/UIKit.h>

@protocol CRConsumableMgmtItemCellDelegate <NSObject>

- (void)crConsumableMgmtItemCellDelegateWithExpClick:(NSIndexPath*)indexPath;

- (void)crConsumableMgmtItemCellDelegateWithReplaceClick:(NSIndexPath*)indexPath;

@end

@interface CRConsumableMgmtItemCell : UITableViewCell

@property(nonatomic, weak)id<CRConsumableMgmtItemCellDelegate> delegate;

+ (instancetype)cellWithTableView:(UITableView *)tableView;
+ (CGFloat)cellHeight;
+ (CGFloat)selectedCellHeight;
- (void)configCellWithIndexPath:(NSIndexPath*)indexPath data:(NSDictionary*)data selectValue:(NSInteger)selectValue;
@end
