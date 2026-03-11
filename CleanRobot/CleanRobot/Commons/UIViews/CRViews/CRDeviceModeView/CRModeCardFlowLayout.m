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

- (instancetype)init
{
    self = [super init];
    if (self) {
        _activeDistance = Fit_Screen_W(160);
        _scaleFactor = 0.25f;
    }
    return self;
}

#pragma mark - 滑动停止时吸附到最近的卡片中心
- (CGPoint)targetContentOffsetForProposedContentOffset:(CGPoint)proposedContentOffset withScrollingVelocity:(CGPoint)velocity
{
    // 计算目标区域（当前拟偏移位置的可视区域）
    CGRect targetRect = CGRectMake(proposedContentOffset.x, 0.0f,
                                  self.collectionView.bounds.size.width,
                                  self.collectionView.bounds.size.height);
    
    // 获取目标区域内的所有cell布局属性
    NSArray<UICollectionViewLayoutAttributes *> *attriArray = [super layoutAttributesForElementsInRect:targetRect];
    // 无cell时返回原偏移
    if (attriArray.count == 0) {
        return proposedContentOffset;
    }
    
    // 计算CollectionView可视区域的水平中点X坐标
    CGFloat horizontalCenterX = proposedContentOffset.x + (self.collectionView.bounds.size.width / 2.0f);
    
    // 找到离中点最近的cell
    CGFloat offsetAdjustment = CGFLOAT_MAX;
    for (UICollectionViewLayoutAttributes *layoutAttributes in attriArray) {
        CGFloat itemHorizontalCenterX = layoutAttributes.center.x;
        // 比较当前cell与中点的距离，找到最近的
        if (fabs(itemHorizontalCenterX - horizontalCenterX) < fabs(offsetAdjustment)) {
            offsetAdjustment = itemHorizontalCenterX - horizontalCenterX;
        }
    }
    
    // 返回最终停留的偏移位置（吸附到最近cell的中心）
    return CGPointMake(proposedContentOffset.x + offsetAdjustment, proposedContentOffset.y);
}

#pragma mark - 滑动时动态缩放cell并调整Y偏移
- (nullable NSArray<UICollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(CGRect)rect
{
    // 获取系统计算的布局属性并复制
    NSArray<UICollectionViewLayoutAttributes *> *originalAttributes = [super layoutAttributesForElementsInRect:rect];
    NSArray<UICollectionViewLayoutAttributes *> *attributesArray = [self copyLayoutAttributes:originalAttributes];

    if (attributesArray.count == 0) {
        return attributesArray;
    }

    // 当前滚动偏移的可视范围
    CGRect visibleRect = CGRectZero;
    visibleRect.origin = self.collectionView.contentOffset;
    visibleRect.size = self.collectionView.bounds.size;

    // 遍历所有cell，动态调整缩放（移除Y轴偏移，保证居中）
    for (UICollectionViewLayoutAttributes *attributes in attributesArray) {
        // 计算cell中心与可视区域中点的水平距离
        CGFloat distance = CGRectGetMidX(visibleRect) - attributes.center.x;
        // 归一化距离（除以activeDistance）
        CGFloat normalizedDistance = fabs(distance / self.activeDistance);
        // 限制缩放比例不小于0.7（避免卡片过小）
        CGFloat zoom = MAX(1 - self.scaleFactor * normalizedDistance, 0.7);
        
        // 设置3D缩放（保持Z轴为1，避免深度变化）
        attributes.transform3D = CATransform3DMakeScale(zoom, zoom, 1.0f);
        
        //改为基于collectionView中心的垂直居中
        attributes.center = CGPointMake(attributes.center.x, CGRectGetMidY(visibleRect));
        // 重置frame偏移（彻底取消Y轴下移）
        attributes.frame = CGRectIntegral(attributes.frame);
    }

    return attributesArray;
}

#pragma mark - 滑动时实时刷新布局实现动态缩放
- (BOOL)shouldInvalidateLayoutForBoundsChange:(CGRect)newBounds
{
    return YES; // 返回YES表示bounds变化时重新计算布局
}

#pragma mark - 复制布局属性避免修改系统原数据
- (NSArray<UICollectionViewLayoutAttributes *> *)copyLayoutAttributes:(NSArray<UICollectionViewLayoutAttributes *> *)attributes
{
    NSMutableArray<UICollectionViewLayoutAttributes *> *copiedAttributes = [NSMutableArray array];
    for (UICollectionViewLayoutAttributes *attribute in attributes) {
        [copiedAttributes addObject:[attribute copy]];
    }
    return copiedAttributes;
}


@end
