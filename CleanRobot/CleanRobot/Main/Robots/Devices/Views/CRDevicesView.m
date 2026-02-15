//
//  CRDevicesView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/19.
//

#import "CRDevicesView.h"
#import "CRDeviceItemCardView.h"
#import "WPPageControl.h"
#import "CRDeviceItemModel.h"
@interface CRDevicesView()<UIScrollViewDelegate>
@property(nonatomic, strong)UIScrollView *scrollView;
@property(nonatomic, strong)WPPageControl *pageControl;
@property(nonatomic, strong)NSMutableArray *dataArr;
@property(nonatomic, strong)NSMutableArray *deviceCardArr;
@end

@implementation CRDevicesView

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews
- (void)layoutCustomViews
{
    [self addSubview:self.scrollView];
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self);
        make.height.offset(440);
    }];
    
    [self addSubview:self.pageControl];
    [self.pageControl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.scrollView.mas_bottom).offset(50);
        make.centerX.equalTo(self.mas_centerX);
        make.width.offset(200);
        make.height.offset(8);
    }];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap)];
    [self addGestureRecognizer:tap];
}


#pragma mark - System Delegate
#pragma UIScrollViewDelegate
- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    CGFloat scrollviewW =  scrollView.frame.size.width;
    CGFloat x = scrollView.contentOffset.x;
    int page = (x + scrollviewW / 2) /  scrollviewW;
    self.pageControl.currentPage = page;
 
}

#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)handleTap
{
    WPLog(@"self.pageControl.currentPage---->%ld",(long)self.pageControl.currentPage);
    CRDeviceItemModel *model = self.dataArr[self.pageControl.currentPage];
    if ([self.delegate respondsToSelector:@selector(crDevicesViewDelegateWithModel:)]) {
        [self.delegate crDevicesViewDelegateWithModel:model];
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configViewWithData:(NSArray *)data
{
    [self.dataArr removeAllObjects];
    [self.dataArr addObjectsFromArray:data];
    [self.deviceCardArr removeAllObjects];
    self.pageControl.hidden = self.dataArr.count == 1;
    [[self.scrollView subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
    self.scrollView.contentSize = CGSizeMake((Screen_W-20)*self.dataArr.count, 440);
    self.pageControl.numberOfPages = (int)self.dataArr.count;
    for (int i = 0; i<self.dataArr.count; i++) {
        CRDeviceItemModel *model = self.dataArr[i];
        CRDeviceItemCardView *itemCardView = [[CRDeviceItemCardView alloc]initWithFrame:CGRectMake((Screen_W-20)*i, 0, Screen_W-20, 440)];
        [self.deviceCardArr addObject:itemCardView];
        itemCardView.tag = 10000+i;
        [itemCardView configViewWithModel:model];
        [self.scrollView addSubview:itemCardView];
    }
}

- (void)configViewWithDeviceData:(NSDictionary*)data
{
    CRDeviceItemCardView *itemCardView = self.deviceCardArr[self.pageControl.currentPage];
    [itemCardView configViewWithDeviceData:data];
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UIScrollView*)scrollView
{
    if (!_scrollView) {
        _scrollView = [[UIScrollView alloc] initWithFrame:CGRectZero];
        _scrollView.delegate = self;
        _scrollView.bounces = NO;
        _scrollView.pagingEnabled = YES;
        _scrollView.delegate = self;
        _scrollView.showsHorizontalScrollIndicator = NO;
    }
    return _scrollView;
}

- (WPPageControl*)pageControl
{
    if (!_pageControl) {
        _pageControl = [[WPPageControl alloc] initWithFrame:CGRectZero];
        _pageControl.cornerRadius = 4;
        _pageControl.dotHeight = 8;
        _pageControl.dotSpace = 6;
        _pageControl.currentDotWidth = 21;
        _pageControl.otherDotWidth = 8;
        _pageControl.otherDotColor = Color_Theme_131F27_10;
        _pageControl.currentDotColor = Color_Theme_131F27;
    }
    return _pageControl;
}

- (NSMutableArray*)dataArr
{
    if (!_dataArr) {
        _dataArr = [NSMutableArray array];
    }
    return _dataArr;
}

- (NSMutableArray*)deviceCardArr
{
    if (!_deviceCardArr) {
        _deviceCardArr = [NSMutableArray array];
    }
    return _deviceCardArr;
}

@end
