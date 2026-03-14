//
//  CRChangeLanguageVC.m
//  CleanRobot
//
//  Created by weaponChen on 2026/2/7.
//

#import "CRChangeLanguageVC.h"
#import "CRLanguageItemCell.h"
#import "CRCommonViews.h"
@interface CRChangeLanguageVC ()<UITableViewDelegate,UITableViewDataSource>
{
    NSString *_language;
    NSString *_languageValue;
}
@property (nonatomic, strong) UITableView* tableView;
@property (nonatomic, strong) NSMutableArray* mData;

@end

@implementation CRChangeLanguageVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = [[WPLanguageUtil sharedManager]localizedStringForKey:@"changeLanguage"];
    [self setSubView];
    [self getData];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIButton *saveBtn = [CRCommonViews createOpButtonWithTitle:[[WPLanguageUtil sharedManager]localizedStringForKey:@"save"] titleColor:Color_White titleFont:PoppinsFontRegular(FontSize20) bgColor:Color_Theme_131F27 radius:34.f borderWidth:0 borderColor:Color_Clear];
    [saveBtn addTarget:self action:@selector(saveClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:saveBtn];
    [saveBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        make.left.equalTo(self.view).offset(20);
        make.right.equalTo(self.view).offset(-20);
        make.height.offset(68);
    }];
    
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(12);
        make.left.right.equalTo(self.view);
        make.bottom.equalTo(saveBtn.mas_top).offset(-12);
    }];
}

#pragma mark - System Delegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.mData.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRLanguageItemCell *cell = [CRLanguageItemCell cellWithTableView:tableView];
    NSDictionary *item = self.mData[indexPath.row];
    [cell configCellWithIndexPath:indexPath language:item[@"title"] selLanguage:_language];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.row];
    _language = item[@"title"];
    _languageValue = item[@"value"];
    [self.tableView reloadData];
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary *item = self.mData[indexPath.row];
    return item[@"title"]  == _language ? [CRLanguageItemCell selCellHeight]: [CRLanguageItemCell cellHeight];
}
#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)saveClick
{
    [[WPLanguageUtil sharedManager] setCurrentLanguage:_languageValue];
    
    if ([self.delegate respondsToSelector:@selector(crChangeLanguageVCDelegateWithLanguage:)]) {
        [self.delegate crChangeLanguageVCDelegateWithLanguage:_language];
        [self.navigationController popViewControllerAnimated:YES];
    }
    
}

#pragma mark - Network Requests

- (void)getData
{
    NSArray *data = @[
        @{
            @"title": @"English",
            @"value": @"en"
        },
        @{
            @"title": @"Deutsch",
            @"value": @"en"
        },
        @{
            @"title": @"Español",
            @"value": @"en"
        },
        @{
            @"title": @"Français",
            @"value": @"en"
        },
        @{
            @"title": @"Italiano",
            @"value": @"en"
        },
        @{
            @"title": @"Chinese",
            @"value": @"zh-Hans"
        },
    ];
    
    for (int i = 0; i<data.count; i++) {
        NSDictionary *item = data[i];
        if ([item[@"title"] isEqualToString:self.language]) {
            _language = item[@"title"];
            _languageValue = item[@"value"];
            break;
        }
    }
    
    [self.mData removeAllObjects];
    [self.mData addObjectsFromArray:data];
    [self.tableView reloadData];
}

#pragma mark - Public Methods


#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (UITableView*)tableView
{
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero];
        _tableView.backgroundColor = [UIColor clearColor];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.showsVerticalScrollIndicator = NO;
    }
    return _tableView;
}

- (NSMutableArray*)mData
{
    if (!_mData) {
        _mData = [NSMutableArray array];
    }
    return _mData;
}

@end
