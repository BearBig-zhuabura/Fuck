//
//  CRTaskRecordItemCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/30.
//

#import <UIKit/UIKit.h>

@interface CRTaskRecordItemCell : UITableViewCell

@property (nonatomic, assign) BOOL isLastCellInSection;

+ (instancetype)cellWithTableView:(UITableView *)tableView;
+ (CGFloat)cellHeight;
- (void)configCellWithIndexPath:(NSIndexPath*)indexPath;

@end
