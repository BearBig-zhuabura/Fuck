//
//  CRAccessoriesItemCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/3.
//

#import <UIKit/UIKit.h>

@interface CRAccessoriesItemCell : UITableViewCell

+ (instancetype)cellWithTableView:(UITableView *)tableView;

+ (CGFloat)cellHeight;

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath data:(NSDictionary*)data;
@end
