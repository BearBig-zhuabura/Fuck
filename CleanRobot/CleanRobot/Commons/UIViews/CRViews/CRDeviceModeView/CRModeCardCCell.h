//
//  CRModeCardCCell.h
//  CleanRobot
//
//  Created by weaponChen on 2026/3/10.
//

#import <UIKit/UIKit.h>

@protocol CRModeCardCCellDelegate <NSObject>

- (void)CRModeCardCCellDelegateChangeCleanModeValue:(NSInteger)value;

@end

@interface CRModeCardCCell : UICollectionViewCell

+ (CGSize)cellSize;

- (void)configCellWithData:(NSDictionary*)data isSimplified:(BOOL)isSimplified indexPath:(NSIndexPath*)indexPath;

@property (nonatomic, weak)id<CRModeCardCCellDelegate>delegate;
@end
