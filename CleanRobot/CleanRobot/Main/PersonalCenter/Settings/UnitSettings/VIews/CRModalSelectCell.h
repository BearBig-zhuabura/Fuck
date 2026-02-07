//
//  CRModalSelectCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import <UIKit/UIKit.h>

@interface CRModalSelectCell : UITableViewCell

+ (instancetype)cellWithTableView:(UITableView *)tableView;

+ (CGFloat)cellHeight;
+ (CGFloat)selCellHeight;

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath title:(NSString*)title value:(NSString*)value;
@end
