//
//  CRModeScrollView.m
//  CleanRobot
//

#import "CRModeScrollView.h"
#import "CRModeCardView.h"

@interface CRModeScrollView()<UIScrollViewDelegate>
{
    CGFloat _cardBaseWidth; //卡片的默认宽度
    CGFloat _cardSpacing; // 卡片之间的间距
}
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) NSArray<CRModeCardView *> *cardViews;
@property (nonatomic, strong) NSArray<NSDictionary *> *modes;
@end

@implementation CRModeScrollView

#pragma mark - Life Cycle
- (instancetype)initWithModeModels:(NSArray<NSDictionary *> *)modes
{
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _cardBaseWidth = 140;
        // 修复：调整间距为卡片宽度（保证逐张滚动+左右侧卡片显示2/3）
        _cardSpacing = _cardBaseWidth;
        self.modes = modes;
        [self layoutCustomViews];
        self.currentIndex = 2;
    }
    return self;
}

#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    _scrollView = [[UIScrollView alloc] init];
    _scrollView.delegate = self;
    _scrollView.pagingEnabled = NO; // 关闭系统分页，自定义分页逻辑
    _scrollView.showsHorizontalScrollIndicator = NO;
    _scrollView.clipsToBounds = NO;
    _scrollView.decelerationRate = UIScrollViewDecelerationRateNormal; // 优化滚动手感
    [self addSubview:_scrollView];
    
    NSMutableArray *cards = [NSMutableArray array];
    for (NSInteger i = 0; i < self.modes.count; i++) {
        CRModeCardView *card = [[CRModeCardView alloc] init];
        [card configureWithData:self.modes[i]];
        
        WPWeakSelf(self);
        card.modeChangedBlock = ^(WPCleanModeType mode) {
            if (weakself.delegate && [weakself.delegate respondsToSelector:@selector(cleanModeScrollView:didChangeModeAtCardIndex:mode:)]) {
                [weakself.delegate cleanModeScrollView:weakself didChangeModeAtCardIndex:i mode:mode];
            }
        };
        
        // 修复：卡片初始位置（基于新的spacing，保证左右侧卡片显示2/3）
        CGFloat cardOriginX = i * _cardSpacing;
        card.frame = CGRectMake(cardOriginX, 0, _cardBaseWidth, _cardBaseWidth);
        
        [self.scrollView addSubview:card];
        [cards addObject:card];
    }
    
    self.cardViews = cards;
    
    [_scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    // 修复：滚动内容尺寸（适配新的spacing）
    CGFloat contentWidth = self.modes.count * _cardSpacing;
    self.scrollView.contentSize = CGSizeMake(contentWidth, _cardBaseWidth);
}

- (void)layoutSubviews
{
    [super layoutSubviews];
    // 修复：内边距计算（保证当前卡片居中）
    CGFloat scrollViewWidth = self.bounds.size.width;
    CGFloat inset = (scrollViewWidth - _cardBaseWidth) / 2.0;
    self.scrollView.contentInset = UIEdgeInsetsMake(0, inset, 0, inset);
    
    // 初始化时强制更新布局
    if (self.scrollView.contentOffset.x == 0 && self.currentIndex > 0) {
        [self scrollToIndex:self.currentIndex animated:NO];
    }
    [self updateCardLayout];
}

- (void)updateCardLayout
{
    CGFloat scrollOffsetX = self.scrollView.contentOffset.x;
    CGFloat scrollViewWidth = self.scrollView.bounds.size.width;
    CGFloat viewCenterX = scrollOffsetX + scrollViewWidth / 2.0; // 滚动视图的中心X坐标
    
    // 修复：重置所有卡片层级，避免多卡片140尺寸问题
    for (CRModeCardView *card in self.cardViews) {
        card.layer.zPosition = 0;
    }
    
    for (NSInteger i = 0; i < self.cardViews.count; i++) {
        CRModeCardView *card = self.cardViews[i];
        
        // 卡片的绝对中心X（相对于scrollView内容）
        CGFloat cardAbsCenterX = (i * _cardSpacing) + (_cardBaseWidth / 2.0);
        // 卡片与视图中心的距离（相对距离）
        CGFloat distance = fabs(cardAbsCenterX - viewCenterX);
        
        // 修复：缩放逻辑（仅当前居中卡片为140，其余按距离缩放，避免多卡片140）
        CGFloat scale;
        if (distance < _cardBaseWidth * 0.1) { // 居中卡片（误差范围）
            scale = 1.0; // 140pt
            card.layer.zPosition = 100; // 最高层级
        } else if (distance < _cardBaseWidth * 1.0) { // 相邻卡片
            scale = 90.0 / 140.0; // 90pt
            card.layer.zPosition = 50;
        } else { // 更远卡片
            scale = 60.0 / 140.0; // 60pt
            card.layer.zPosition = 10;
        }
        
        // 更新卡片尺寸和显示状态
        [card updateSizeWithScale:scale];
        
        // 修复：左右侧卡片显示2/3逻辑
        BOOL isLeftMost = (i == 0) && (self.currentIndex > 0);
        BOOL isRightMost = (i == self.modes.count - 1) && (self.currentIndex < self.modes.count - 1);
        if (isLeftMost || isRightMost) {
            // 强制显示2/3宽度
            CGRect frame = card.frame;
            frame.size.width = _cardBaseWidth * 2.0/3.0;
            card.frame = frame;
        }
    }
}

#pragma mark - UIScrollViewDelegate
- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    [self updateCardLayout];
}

// 修复：滚动停止时精准定位（逐张滚动，优化交互）
- (void)scrollViewWillEndDragging:(UIScrollView *)scrollView withVelocity:(CGPoint)velocity targetContentOffset:(inout CGPoint *)targetContentOffset
{
    CGFloat scrollViewWidth = scrollView.bounds.size.width;
    CGFloat contentWidth = scrollView.contentSize.width - scrollViewWidth;
    
    // 计算目标索引（基于滑动偏移和速度）
    CGFloat targetX = targetContentOffset->x;
    NSInteger targetIndex = round(targetX / _cardSpacing);
    
    // 边界保护
    targetIndex = MAX(0, MIN(targetIndex, self.modes.count - 1));
    
    // 计算最终偏移（保证卡片居中）
    CGFloat finalOffsetX = targetIndex * _cardSpacing;
    // 限制最大偏移（避免滚动出边界）
    finalOffsetX = MAX(0, MIN(finalOffsetX, contentWidth));
    
    // 强制定位到目标卡片
    *targetContentOffset = CGPointMake(finalOffsetX, 0);
    self.currentIndex = targetIndex;
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView
{
    // 修复：精准计算当前索引
    CGFloat scrollViewWidth = scrollView.bounds.size.width;
    CGFloat viewCenterX = scrollView.contentOffset.x + scrollViewWidth / 2.0;
    NSInteger newIndex = round(viewCenterX / _cardSpacing);
    newIndex = MAX(0, MIN(newIndex, self.modes.count - 1));
    
    if (newIndex != self.currentIndex) {
        self.currentIndex = newIndex;
        // 强制滚动到精准位置（避免偏移）
        [self scrollToIndex:newIndex animated:YES];
        
        if (self.delegate && [self.delegate respondsToSelector:@selector(cleanModeScrollView:didSwitchToIndex:mode:)]) {
            [self.delegate cleanModeScrollView:self didSwitchToIndex:newIndex mode:self.modes[newIndex]];
        }
    }
}

#pragma mark - Public Methods
- (void)scrollToIndex:(NSInteger)index animated:(BOOL)animated
{
    if (index < 0 || index >= self.modes.count) return;
    
    CGFloat scrollViewWidth = self.bounds.size.width;
    CGFloat contentWidth = self.scrollView.contentSize.width - scrollViewWidth;
    CGFloat targetOffsetX = index * _cardSpacing;
    // 边界保护（保证最左/最右卡片能居中）
    targetOffsetX = MAX(0, MIN(targetOffsetX, contentWidth));
    
    [self.scrollView setContentOffset:CGPointMake(targetOffsetX, 0) animated:animated];
    self.currentIndex = index;
    [self updateCardLayout]; // 强制更新布局
}

#pragma mark - Getters
- (NSInteger)currentIndex
{
    // 修复：基于实际spacing计算索引
    return round(self.scrollView.contentOffset.x / _cardSpacing);
}

@end
