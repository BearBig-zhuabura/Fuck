//
//  CRDeviceItemCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/18.
//

#import <UIKit/UIKit.h>

@interface CRDeviceItemCell : UITableViewCell

+ (instancetype)cellWithTableView:(UITableView *)tableView;

+ (CGFloat)cellHeight;

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath title:(NSString*)title selDeviceId:(NSString*)selDeviceId ids:(NSString*)ids;
@end
