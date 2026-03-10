//
//  CRModeCardCCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/10.
//

#import <UIKit/UIKit.h>

@interface CRModeCardCCell : UICollectionViewCell

+ (CGSize)cellSize;

- (void)configCellWithIndexPath:(NSIndexPath*)indexPath;
@end
