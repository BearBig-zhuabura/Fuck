//
//  CRRetrievalSetVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/2.
//

#import "CRRetrievalSetVC.h"
#import "CRMarginLineSetView.h"
@interface CRRetrievalSetVC ()
@property(nonatomic, strong)CRMarginLineSetView *setView;
@end

@implementation CRRetrievalSetVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"retrievalSet"];
    [self setSubView];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    
    [self.view addSubview:self.setView];
    [self.setView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        make.left.right.equalTo(self.view).inset(20);
    }];
}

#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response


#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (CRMarginLineSetView*)setView
{
    if (!_setView) {
        _setView = [[CRMarginLineSetView alloc] initWithFrame:CGRectZero];
    }
    return _setView;
}

@end
