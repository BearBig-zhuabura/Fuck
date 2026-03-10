//
//  CRModeCardView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/24.
//

#import "CRModeCardView.h"
#import "CRModeCardCCell.h"
#import "CRModeCardFlowLayout.h"
@interface CRModeCardView()<UICollectionViewDataSource, UICollectionViewDelegate, CAAnimationDelegate>
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, copy) NSArray<NSDictionary *> *modeModels;
@property (nonatomic, assign) NSInteger selectedIndex;

@end

@implementation CRModeCardView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame modeModels:(NSArray<NSDictionary *> *)modes
{
    if (self = [super initWithFrame:frame]) {
        self.modeModels = modes;
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    // 初始化自定义布局
    CRModeCardFlowLayout *layout = [[CRModeCardFlowLayout alloc] init];
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.sectionInset = UIEdgeInsetsMake(0, 214, 0, 214);
    layout.minimumLineSpacing = -40;
    layout.itemSize = CGSizeMake(107, 130);
    
    // CollectionView 尺寸计算
    CGFloat xPadding = 0;
    CGFloat collectionW = Screen_W - xPadding * 2;
    CGFloat collectionH = 140;
    CGFloat collectionY = 275;
    
    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(xPadding, collectionY, collectionW, collectionH) collectionViewLayout:layout];
    self.collectionView.backgroundColor = [UIColor clearColor];
    self.collectionView.showsHorizontalScrollIndicator = NO;
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    [self.collectionView registerClass:[CRModeCardCCell class] forCellWithReuseIdentifier:@"CRModeCardCCell"];
    
    [self addSubview:self.collectionView];
    
    // models数量小于2时禁用滚动
    if (self.modeModels.count < 2) {
        self.collectionView.scrollEnabled = NO;
    } else {
        self.collectionView.scrollEnabled = YES;
    }
    
    // 默认选中索引
    self.selectedIndex = 2;
    [self scrollToItemWithAnimation:YES index:self.selectedIndex];
}



#pragma mark - System Delegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.modeModels.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    CRModeCardCCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"CRModeCardCCell" forIndexPath:indexPath];
    
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath
{
    return [CRModeCardCCell cellSize];
}

#pragma mark - UICollectionViewDelegate
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSInteger index = indexPath.row;
    
    // 计算CollectionView中心位置对应的cell索引
    CGPoint pointInView = [self convertPoint:collectionView.center toView:collectionView];
    NSIndexPath *centerIndexPath = [collectionView indexPathForItemAtPoint:pointInView];
    NSInteger centerIndex = centerIndexPath ? centerIndexPath.row : 0;
    WPLog(@"cnterIndex: %ld", centerIndex);
    
    if (index == centerIndex) {
        // 点击中间cell：切换图片+添加翻页动画
        CRModeCardCCell *cell = (CRModeCardCCell *)[collectionView cellForItemAtIndexPath:indexPath];
        // 更新选中索引+触发回调
        self.selectedIndex = index;
    } else {
        // 点击侧边cell：滚动到中间
        [self scrollToItemWithAnimation:YES index:index];
        WPLog(@"点击下标：%ld", index);
    }
}

#pragma mark - UIScrollViewDelegate
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    CGPoint pointInView = [self convertPoint:self.collectionView.center toView:self.collectionView];
    NSIndexPath *indexPath = [self.collectionView indexPathForItemAtPoint:pointInView];
    NSInteger index = indexPath ? indexPath.row : 0;
    NSLog(@"滚动至下标：%ld", index);
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGPoint pointInView = [self convertPoint:self.collectionView.center toView:self.collectionView];
    NSIndexPath *centerIndexPath = [self.collectionView indexPathForItemAtPoint:pointInView];
    NSInteger index = centerIndexPath ? centerIndexPath.row : 0;
    
    // 调整cell层级（bringSubviewToFront）
    NSArray *offsetIndexs = @[@(index-2), @(index+2), @(index-1), @(index+1), @(index)];
    for (NSNumber *offsetNum in offsetIndexs) {
        NSInteger offsetIndex = [offsetNum integerValue];
        if (offsetIndex >= 0 && offsetIndex < self.modeModels.count) {
            NSIndexPath *offsetIndexPath = [NSIndexPath indexPathForItem:offsetIndex inSection:0];
            UICollectionViewCell *cell = [self.collectionView cellForItemAtIndexPath:offsetIndexPath];
            if (cell) {
                [self.collectionView bringSubviewToFront:cell];
            }
        }
    }
}
#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods
- (void)scrollToItemWithAnimation:(BOOL)animation index:(NSInteger)index
{
    // 边界保护
    NSInteger targetIndex = (index < self.modeModels.count) ? index : 0;
    NSIndexPath *indexPath = [NSIndexPath indexPathForItem:targetIndex inSection:0];
    [self.collectionView scrollToItemAtIndexPath:indexPath atScrollPosition:UICollectionViewScrollPositionCenteredHorizontally animated:animation];
    
    [self.collectionView reloadData];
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
