//
//  CRDeviceVersionItemCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/15.
//

#import <UIKit/UIKit.h>
@class CRDeviceVersionItemModel;
@interface CRDeviceVersionItemCell : UITableViewCell

+ (instancetype)cellWithTableView:(UITableView *)tableView;

+ (CGFloat)cellHeight;

- (void)configCellWithModel:(CRDeviceVersionItemModel*)model;
@end
