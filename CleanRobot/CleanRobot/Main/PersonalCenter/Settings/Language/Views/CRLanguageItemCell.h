//
//  CRLanguageItemCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import <UIKit/UIKit.h>

@interface CRLanguageItemCell : UITableViewCell

+ (instancetype)cellWithTableView:(UITableView *)tableView;

+ (CGFloat)cellHeight;
+ (CGFloat)selCellHeight;

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath language:(NSString*)language selLanguage:(NSString*)selLanguage;
@end
