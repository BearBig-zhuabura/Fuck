//
//  CRModeCardView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/24.
//

#import "CRModeCardView.h"
#import "CRModeCardCCell.h"
#import "CRModeCardFlowLayout.h"
@interface CRModeCardView()<UICollectionViewDataSource, UICollectionViewDelegate, CRModeCardCCellDelegate>
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, copy) NSArray<NSDictionary *> *modeModels;
@property (nonatomic, assign) NSInteger selectedIndex;

@end

@implementation CRModeCardView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame modeModels:(NSArray<NSDictionary *> *)modes selectIndex:(NSInteger)selectIndex
{
    if (self = [super initWithFrame:frame]) {
        self.modeModels = modes;
        self.selectedIndex = selectIndex;
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    CRModeCardFlowLayout *layout = [[CRModeCardFlowLayout alloc] init];
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.sectionInset = UIEdgeInsetsMake(0, Fit_Screen_W(160), 0, Fit_Screen_W(160));
    layout.minimumLineSpacing = -Fit_Screen_W(70);
    layout.itemSize = CGSizeMake(Fit_Screen_W(160), Fit_Screen_W(160));
    
    CGFloat collectionW = Screen_W ;
    // 增加 collectionView 高度，为上下阴影预留空间（每边预留 40pt）
    CGFloat collectionH = Fit_Screen_W(160) + 80;
    CGFloat collectionY = 10 - 40;
    
    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, collectionY, collectionW, collectionH) collectionViewLayout:layout];
    self.collectionView.backgroundColor = Color_Clear;
    self.collectionView.showsHorizontalScrollIndicator = NO;
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    // 禁用裁剪，让阴影可以显示出来
    self.collectionView.clipsToBounds = NO;
    [self.collectionView registerClass:[CRModeCardCCell class] forCellWithReuseIdentifier:@"CRModeCardCCell"];
    
    [self addSubview:self.collectionView];
    
    // models 数量小于 2 时禁用滚动
    if (self.modeModels.count < 2) {
        self.collectionView.scrollEnabled = NO;
    } else {
        self.collectionView.scrollEnabled = YES;
    }
    
    [self scrollToItemWithAnimation:YES index:self.selectedIndex];
}



#pragma mark - System Delegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return self.modeModels.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    CRModeCardCCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"CRModeCardCCell" forIndexPath:indexPath];
    cell.delegate = self;
    [cell configCellWithData:self.modeModels[indexPath.row] isSelected:self.selectedIndex == indexPath.row indexPath:indexPath];
    return cell;
}

#pragma mark - UICollectionViewDelegate
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    NSInteger index = indexPath.row;
    
    // 计算CollectionView中心位置对应的cell索引
    CGPoint pointInView = [self convertPoint:collectionView.center toView:collectionView];
    NSIndexPath *centerIndexPath = [collectionView indexPathForItemAtPoint:pointInView];
    NSInteger centerIndex = centerIndexPath ? centerIndexPath.row : 0;
    WPLog(@"cnterIndex: %ld", centerIndex);
    
    if (index == centerIndex) {
        // 更新选中索引+触发回调
        if (self.selectedIndex != index) {
            self.selectedIndex = index;
            [self refreshVisibleCells];
        }
    } else {
        // 点击侧边cell：滚动到中间
        [self scrollToItemWithAnimation:YES index:index];
        WPLog(@"点击下标：%ld", index);
    }
}

#pragma mark - UIScrollViewDelegate
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView
{
    CGPoint pointInView = [self convertPoint:self.collectionView.center toView:self.collectionView];
    NSIndexPath *indexPath = [self.collectionView indexPathForItemAtPoint:pointInView];
    NSInteger index = indexPath ? indexPath.row : 0;
    WPLog(@"滚动至下标：%ld", index);

    if (self.selectedIndex != index) {
        self.selectedIndex = index;
        
        [self refreshVisibleCells];
        
        if ([self.delegate respondsToSelector:@selector(startModeDidSwitchToIndex:mode:)]) {
            [self.delegate startModeDidSwitchToIndex:self.selectedIndex mode: self.modeModels[self.selectedIndex]];
        }
    }
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    CGPoint pointInView = [self convertPoint:self.collectionView.center toView:self.collectionView];
    NSIndexPath *centerIndexPath = [self.collectionView indexPathForItemAtPoint:pointInView];
    NSInteger index = centerIndexPath ? centerIndexPath.row : 0;
    [self adjustCellZIndexWithCenterIndex:index];
}


#pragma mark - Custom Delegate
#pragma CRModeCardCCellDelegate
- (void)CRModeCardCCellDelegateChangeCleanModeValue:(NSInteger)value
{
    if ([self.delegate respondsToSelector:@selector(cleanModeDidChangeModeAtCardIndex:modeValue:cleanModeValue:)]) {
        NSDictionary *dict = self.modeModels[self.selectedIndex];
        NSNumber *modeValue = dict[@"value"];
        [self.delegate cleanModeDidChangeModeAtCardIndex:self.selectedIndex modeValue:[modeValue integerValue] cleanModeValue:value];
    }
}

#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods
///滚动到指定index
- (void)scrollToItemWithAnimation:(BOOL)animation index:(NSInteger)index
{
    // 边界保护
    NSInteger targetIndex = (index < self.modeModels.count && index >=0) ? index : 0;
    NSIndexPath *indexPath = [NSIndexPath indexPathForItem:targetIndex inSection:0];
    [self.collectionView scrollToItemAtIndexPath:indexPath atScrollPosition:UICollectionViewScrollPositionCenteredHorizontally animated:animation];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.selectedIndex = targetIndex;
        [self refreshVisibleCells];
        [self adjustCellZIndexWithCenterIndex:targetIndex];
    });
}

// 优化层级调整逻辑：按距离中心由远到近调整，确保中心cell在最上层
- (void)adjustCellZIndexWithCenterIndex:(NSInteger)centerIndex
{
    // 定义偏移优先级：先调整远的，最后调整中心（保证中心在最上层）
    NSArray *offsetPriority = @[@(centerIndex-2), @(centerIndex+2), @(centerIndex-1), @(centerIndex+1), @(centerIndex)];
    NSMutableArray *validIndexPaths = [NSMutableArray array];
    
    // 筛选有效indexPath
    for (NSNumber *offsetNum in offsetPriority) {
        NSInteger offsetIndex = [offsetNum integerValue];
        if (offsetIndex >= 0 && offsetIndex < self.modeModels.count) {
            NSIndexPath *indexPath = [NSIndexPath indexPathForItem:offsetIndex inSection:0];
            [validIndexPaths addObject:indexPath];
        }
    }
    
    // 按优先级调整层级（后调整的会覆盖前的，保证中心cell在最上层）
    for (NSIndexPath *indexPath in validIndexPaths) {
        UICollectionViewCell *cell = [self.collectionView cellForItemAtIndexPath:indexPath];
        if (cell) {
            [self.collectionView bringSubviewToFront:cell];
        }
    }
}

/// 精准刷新可见cell（保留层级，仅更新样式）
- (void)refreshVisibleCells
{
    // 获取所有可见cell的indexPath
    NSArray<NSIndexPath *> *visibleIndexPaths = self.collectionView.indexPathsForVisibleItems;
    for (NSIndexPath *indexPath in visibleIndexPaths) {
        CRModeCardCCell *cell = (CRModeCardCCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
        if (cell) {
            // 重新配置cell样式（关键：同步isSimplified状态）
            [cell configCellWithData:self.modeModels[indexPath.row]
                          isSelected:(self.selectedIndex == indexPath.row)
                          indexPath:indexPath];
        }
    }
    // 刷新后重新调整层级（避免样式更新影响ZIndex）
    [self adjustCellZIndexWithCenterIndex:self.selectedIndex];
}

#pragma mark - Setters


#pragma mark - Getters
- (NSArray*)modeModels
{
    if (!_modeModels) {
        _modeModels = [NSArray array];
    }
    return _modeModels;
}


@end
