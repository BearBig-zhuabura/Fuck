//
//  CRModeInfoItemCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/26.
//

#import <UIKit/UIKit.h>

@protocol CRModeInfoItemCellDelegate <NSObject>

- (void)crModeInfoItemCellDelegateWithIndexPath:(NSIndexPath*)indexPath cleanModeIndex:(NSInteger)cleanModeIndex;

@end

@interface CRModeInfoItemCell : UITableViewCell

+ (instancetype)cellWithTableView:(UITableView *)tableView;

+ (CGFloat)cellHeight;
+ (CGFloat)selectedCellHeight;

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath data:(NSDictionary*)data selectedMode:(NSInteger)selectedMode;

@property (nonatomic,weak)id<CRModeInfoItemCellDelegate>delegate;
@end
