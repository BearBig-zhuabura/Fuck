//
//  WPRefreshFooter.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/24.
//

#import "WPRefreshFooter.h"

@interface WPRefreshFooter()

@end

@implementation WPRefreshFooter

#pragma mark - Life Cycle

#pragma mark - 重写方法 基本设置
- (void)prepare
{
    [super prepare];
    
    // 设置文字
    [self setTitle:@"上拉加载更多" forState:MJRefreshStateIdle];
    [self setTitle:@"正在加载中..." forState:MJRefreshStateRefreshing];
    [self setTitle:@"没有更多了" forState:MJRefreshStateNoMoreData];
}

#pragma mark - Layout SubViews


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters



@end
