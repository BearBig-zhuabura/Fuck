//
//  CRDeviceBaseInfoItemCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import <UIKit/UIKit.h>

@interface CRDeviceBaseInfoItemCell : UITableViewCell

+ (instancetype)cellWithTableView:(UITableView *)tableView;

+ (CGFloat)cellHeight;

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath;
@end
