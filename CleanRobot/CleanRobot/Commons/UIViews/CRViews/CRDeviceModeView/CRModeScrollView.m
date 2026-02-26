//
//  CRModeScrollView.m
//  CleanRobot
//

#import "CRModeScrollView.h"
#import "CRModeCardView.h"

@interface CRModeScrollView()<UIScrollViewDelegate>
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) NSArray<CRModeCardView *> *cardViews;
@property (nonatomic, strong) NSArray<NSDictionary *> *modes;
@property (nonatomic, assign) CGFloat cardBaseWidth;
@property (nonatomic, assign) CGFloat cardSpacing;
@end

@implementation CRModeScrollView

#pragma mark - Life Cycle

- (instancetype)initWithModeModels:(NSArray<NSDictionary *> *)modes
{
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _cardBaseWidth = 140;
        // 卡片间距为基准宽度的0.6倍
        _cardSpacing = _cardBaseWidth * 0.6;
        self.modes = modes;
        [self setupUI];
        self.currentIndex = 2;
    }
    return self;
}

#pragma mark - Setup UI

- (void)setupUI
{
    // 配置scrollView
    _scrollView = [[UIScrollView alloc] init];
    _scrollView.delegate = self;
    _scrollView.pagingEnabled = NO;
    _scrollView.showsHorizontalScrollIndicator = NO;
    _scrollView.clipsToBounds = NO;
    _scrollView.decelerationRate = UIScrollViewDecelerationRateFast;
    [self addSubview:_scrollView];
    
    // 创建卡片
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
        
        // 设置卡片初始位置
        CGFloat cardOriginX = i * _cardSpacing;
        card.frame = CGRectMake(cardOriginX, 0, _cardBaseWidth, _cardBaseWidth);
        
        [self.scrollView addSubview:card];
        [cards addObject:card];
    }
    
    self.cardViews = cards;
    
    // 设置scrollView约束
    [_scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    // 设置scrollView内容尺寸
    CGFloat contentWidth = (self.modes.count - 1) * _cardSpacing + _cardBaseWidth;
    self.scrollView.contentSize = CGSizeMake(contentWidth, _cardBaseWidth);
}

#pragma mark - Layout

- (void)layoutSubviews
{
    [super layoutSubviews];
    
    // 设置scrollView的内边距，使当前卡片居中
    CGFloat scrollViewWidth = self.bounds.size.width;
    CGFloat inset = (scrollViewWidth - _cardBaseWidth) / 2.0;
    self.scrollView.contentInset = UIEdgeInsetsMake(0, inset, 0, inset);
    
    // 初始化时滚动到指定索引
    if (self.scrollView.contentOffset.x == 0 && self.currentIndex > 0) {
        [self scrollToIndex:self.currentIndex animated:NO];
    }
    
    // 更新卡片布局
    [self updateCardLayout];
}

#pragma mark - Update Card Layout

- (void)updateCardLayout
{
    CGFloat scrollOffsetX = self.scrollView.contentOffset.x;
    CGFloat scrollViewWidth = self.scrollView.bounds.size.width;
    CGFloat viewCenterX = scrollOffsetX + scrollViewWidth / 2.0;
    
    for (NSInteger i = 0; i < self.cardViews.count; i++) {
        CRModeCardView *card = self.cardViews[i];
        
        // 计算卡片中心相对于scrollView内容的X坐标
        CGFloat cardCenterX = i * _cardSpacing + _cardBaseWidth / 2.0;
        
        // 计算卡片与视图中心的距离
        CGFloat distance = fabs(cardCenterX - viewCenterX);
        
        // 计算卡片所在的层级（0表示居中，1表示第一层，以此类推）
        NSInteger layerIndex = round(distance / _cardSpacing);
        layerIndex = MAX(0, layerIndex);
        
        // 按照1/3比例递减缩放
        // 居中卡片：140pt (scale = 1.0)
        // 第一层：140 * 2/3 ≈ 93.33pt (scale = 2/3)
        // 第二层：140 * (2/3)^2 ≈ 62.22pt (scale = 4/9)
        // 以此类推...
        CGFloat scale = pow(2.0 / 3.0, layerIndex);
        
        // 更新卡片外观
        [card updateSizeWithScale:scale];
        
        // 设置层级（居中卡片层级最高）
        card.layer.zPosition = 1000 - layerIndex * 200;
    }
}

#pragma mark - UIScrollViewDelegate

- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    [self updateCardLayout];
}

- (void)scrollViewWillEndDragging:(UIScrollView *)scrollView 
                     withVelocity:(CGPoint)velocity 
              targetContentOffset:(inout CGPoint *)targetContentOffset
{
    CGFloat targetX = targetContentOffset->x;
    
    // 计算目标索引
    NSInteger targetIndex = round(targetX / _cardSpacing);
    
    // 边界保护
    targetIndex = MAX(0, MIN(targetIndex, self.modes.count - 1));
    
    // 计算最终偏移量
    CGFloat finalOffsetX = targetIndex * _cardSpacing;
    
    // 边界保护（避免滚动出边界）
    CGFloat maxOffsetX = (self.modes.count - 1) * _cardSpacing;
    finalOffsetX = MAX(0, MIN(finalOffsetX, maxOffsetX));
    
    // 强制定位到目标卡片
    *targetContentOffset = CGPointMake(finalOffsetX, 0);
    self.currentIndex = targetIndex;
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView
{
    // 计算当前索引
    CGFloat scrollViewWidth = scrollView.bounds.size.width;
    CGFloat viewCenterX = scrollView.contentOffset.x + scrollViewWidth / 2.0;
    NSInteger newIndex = round(viewCenterX / _cardSpacing);
    newIndex = MAX(0, MIN(newIndex, self.modes.count - 1));
    
    if (newIndex != self.currentIndex) {
        self.currentIndex = newIndex;
        
        // 强制滚动到精准位置
        [self scrollToIndex:newIndex animated:YES];
        
        // 通知代理
        if (self.delegate && [self.delegate respondsToSelector:@selector(cleanModeScrollView:didSwitchToIndex:mode:)]) {
            [self.delegate cleanModeScrollView:self didSwitchToIndex:newIndex mode:self.modes[newIndex]];
        }
    }
}

#pragma mark - Public Methods

- (void)scrollToIndex:(NSInteger)index animated:(BOOL)animated
{
    if (index < 0 || index >= self.modes.count) return;
    
    CGFloat targetOffsetX = index * _cardSpacing;
    
    // 边界保护
    CGFloat maxOffsetX = (self.modes.count - 1) * _cardSpacing;
    targetOffsetX = MAX(0, MIN(targetOffsetX, maxOffsetX));
    
    [self.scrollView setContentOffset:CGPointMake(targetOffsetX, 0) animated:animated];
    self.currentIndex = index;
    [self updateCardLayout];
}

#pragma mark - Getters

- (NSInteger)currentIndex
{
    return round(self.scrollView.contentOffset.x / _cardSpacing);
}

@end
