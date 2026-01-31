//
//  CRRegionVC.m
//  Weapon
//
//  Created by weaponChen on 2026/1/13.
//

#import "CRRegionVC.h"
#import "CRRegionItemCell.h"
#import "CRRegionItemModel.h"
#import "CRCommonApiManager.h"
@interface CRRegionVC ()<UITableViewDelegate,UITableViewDataSource>
{
    NSString *_region;
    NSInteger _regionId;
}
@property (nonatomic, strong) UITableView* tableView;
@property (nonatomic, strong) NSMutableArray* mData;
@property (nonatomic, strong) NSDictionary *regionData;
@end

@implementation CRRegionVC

#pragma mark - Life Cycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = NSLocalizedString(@"selectCountryRegion", nil);
    _region = @"";
    _regionId = 0;
    [self setSubView];
    [self getData];
}


#pragma mark - Layout SubViews
- (void)setSubView
{
    UIButton *saveBtn = [[UIButton alloc] init];
    saveBtn.layer.cornerRadius = 34.f;
    [saveBtn setBackgroundColor:Color_Theme_131F27];
    [saveBtn setTitle:NSLocalizedString(@"save", nil) forState:UIControlStateNormal];
    [saveBtn setTitleColor:Color_White forState:UIControlStateNormal];
    saveBtn.titleLabel.font = PoppinsFontRegular(20);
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
#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.mData.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRRegionItemCell *cell = [CRRegionItemCell cellWithTableView:tableView];
    CRRegionItemModel *model = self.mData[indexPath.row];
    [cell configCellWithIndexPath:indexPath selRegionId:_regionId data:model];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRRegionItemModel *model = self.mData[indexPath.row];
    _regionId = model.ID;
    _region = model.CountryNameEn;
    [self.tableView reloadData];
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CRRegionItemModel *model = self.mData[indexPath.row];
    return model.ID  == _regionId ? [CRRegionItemCell selCellHeight]: [CRRegionItemCell cellHeight];
}

#pragma mark - Custom Delegate

#pragma mark - Event Response
- (void)saveClick
{
    if ([self.delegate respondsToSelector:@selector(wpBaseViewControllerDelegateWithRegion:regionId:)]) {
        [self.delegate wpBaseViewControllerDelegateWithRegion:_region regionId:_regionId];
        
        [self.navigationController popViewControllerAnimated:YES];
    }
    
}

#pragma mark - Network Requests

- (void)getData
{
    [CRCommonApiManager doGetCountrySelectListWithResult:^(NSDictionary * _Nonnull data, NSString * _Nonnull resultCode) {
        [self.mData removeAllObjects];
        if (data != nil) {
            self.mData = [CRRegionItemModel mj_objectArrayWithKeyValuesArray:data];
            if (self.selRegionId != 0) {
                self->_regionId = self.selRegionId;
                for (int i = 0; i<self.mData.count; i++) {
                    CRRegionItemModel *model = self.mData[i];
                    if (self->_regionId == model.ID) {
                        self->_region = model.CountryNameEn;
                    }
                }
            }
        }
        [self.tableView reloadData];
    }];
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
