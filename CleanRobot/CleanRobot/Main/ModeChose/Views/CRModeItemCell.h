//
//  CRModeItemCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/22.
//

#import <UIKit/UIKit.h>

@protocol CRModeItemCellDelegate <NSObject>

- (void)crModeItemCellDelegateWithIndexPath:(NSIndexPath*)indexPath;

@end

@interface CRModeItemCell : UITableViewCell

+ (instancetype)cellWithTableView:(UITableView *)tableView;

+ (CGFloat)cellHeight;
+ (CGFloat)selectedCellHeight;

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath data:(NSDictionary*)data selectedMode:(NSString*)selectedMode;

@property (nonatomic,weak)id<CRModeItemCellDelegate>delegate;
@end
