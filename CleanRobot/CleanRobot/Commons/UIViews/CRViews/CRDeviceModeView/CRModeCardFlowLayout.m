//
//  CRModeCardFlowLayout.m
//  CleanRobot
//
//  Created by weaponChen on 2026/3/10.
//

#import "CRModeCardFlowLayout.h"
@interface CRModeCardFlowLayout ()
@property (nonatomic, assign) CGFloat activeDistance;   // 垂直缩放除以系数
@property (nonatomic, assign) CGFloat scaleFactor;      // 缩放系数（越大缩放越明显）
@end
@implementation CRModeCardFlowLayout

- (instancetype)init {
    self = [super init];
    if (self) {
        _activeDistance = 140.0f;
        _scaleFactor = 0.25f;
    }
    return self;
}

#pragma mark - 核心：滑动停止时吸附到最近的卡片中心
- (CGPoint)targetContentOffsetForProposedContentOffset:(CGPoint)proposedContentOffset withScrollingVelocity:(CGPoint)velocity {
    // 1. 计算目标区域（当前拟偏移位置的可视区域）
    CGRect targetRect = CGRectMake(proposedContentOffset.x, 0.0f,
                                  self.collectionView.bounds.size.width,
                                  self.collectionView.bounds.size.height);
    
    // 2. 获取目标区域内的所有cell布局属性（iOS15+ 无废弃API，直接使用）
    NSArray<UICollectionViewLayoutAttributes *> *attriArray = [super layoutAttributesForElementsInRect:targetRect];
    if (attriArray.count == 0) {
        return proposedContentOffset; // 无cell时返回原偏移
    }
    
    // 3. 计算CollectionView可视区域的水平中点X坐标
    CGFloat horizontalCenterX = proposedContentOffset.x + (self.collectionView.bounds.size.width / 2.0f);
    
    // 4. 找到离中点最近的cell
    CGFloat offsetAdjustment = CGFLOAT_MAX;
    for (UICollectionViewLayoutAttributes *layoutAttributes in attriArray) {
        CGFloat itemHorizontalCenterX = layoutAttributes.center.x;
        // 比较当前cell与中点的距离，找到最近的
        if (fabs(itemHorizontalCenterX - horizontalCenterX) < fabs(offsetAdjustment)) {
            offsetAdjustment = itemHorizontalCenterX - horizontalCenterX;
        }
    }
    
    // 5. 返回最终停留的偏移位置（吸附到最近cell的中心）
    return CGPointMake(proposedContentOffset.x + offsetAdjustment, proposedContentOffset.y);
}

#pragma mark - 核心：滑动时动态缩放cell并调整Y偏移
- (nullable NSArray<UICollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(CGRect)rect {
    // 1. 获取系统计算的布局属性并复制（避免修改原数据导致崩溃）
    NSArray<UICollectionViewLayoutAttributes *> *originalAttributes = [super layoutAttributesForElementsInRect:rect];
    NSArray<UICollectionViewLayoutAttributes *> *attributesArray = [self copyLayoutAttributes:originalAttributes];
    
    if (attributesArray.count == 0) {
        return attributesArray;
    }
    
    // 2. 计算可视区域（当前滚动偏移的可视范围）
    CGRect visibleRect = CGRectZero;
    visibleRect.origin = self.collectionView.contentOffset;
    visibleRect.size = self.collectionView.bounds.size;
    
    // 3. 遍历所有cell，动态调整缩放和Y偏移
    for (UICollectionViewLayoutAttributes *attributes in attributesArray) {
        // 计算cell中心与可视区域中点的水平距离
        CGFloat distance = CGRectGetMidX(visibleRect) - attributes.center.x;
        // 归一化距离（除以activeDistance）
        CGFloat normalizedDistance = fabs(distance / self.activeDistance);
        // 计算缩放比例（1 - 缩放系数 * 归一化距离）
        CGFloat zoom = 1 - self.scaleFactor * normalizedDistance;
        
        // 设置3D缩放（保持Z轴为1，避免深度变化）
        attributes.transform3D = CATransform3DMakeScale(zoom, zoom, 1.0f);
        // 调整Y轴偏移（与距离和缩放系数相关）
        attributes.frame = CGRectOffset(attributes.frame, 0, fabs(distance * self.scaleFactor));
    }
    
    return attributesArray;
}

#pragma mark - 滑动时实时刷新布局（实现动态缩放）
- (BOOL)shouldInvalidateLayoutForBoundsChange:(CGRect)newBounds {
    return YES; // 返回YES表示bounds变化时重新计算布局
}

#pragma mark - 辅助方法：复制布局属性（避免修改系统原数据）
- (NSArray<UICollectionViewLayoutAttributes *> *)copyLayoutAttributes:(NSArray<UICollectionViewLayoutAttributes *> *)attributes {
    NSMutableArray<UICollectionViewLayoutAttributes *> *copiedAttributes = [NSMutableArray array];
    for (UICollectionViewLayoutAttributes *attribute in attributes) {
        [copiedAttributes addObject:[attribute copy]];
    }
    return copiedAttributes;
}


@end
