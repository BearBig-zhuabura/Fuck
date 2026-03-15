//
//  CRDeviceItemsView.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/30.
//

#import "CRDeviceItemsView.h"
#import "CRCommonViews.h"
#import "CRItemCellView.h"
@interface CRDeviceItemsView()
@property(nonatomic, strong)NSArray *mData;
@end

@implementation CRDeviceItemsView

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
    CGFloat y = 0;
    for (int i = 0; i<self.mData.count; i++) {
        NSDictionary *item = self.mData[i];
        NSArray *sItems = item[@"items"];
        UIView *view = [CRCommonViews createCircleViewWithBgColor:Color_Theme_131F27_4 radius:16.f];
        if (i>0) {
            NSDictionary *pitem = self.mData[i-1];
            NSArray *psItems = pitem[@"items"];
            y += 64*psItems.count;
        }
        view.frame = CGRectMake(0, 12*i + y, Screen_W-40, sItems.count*64);
        for (int j=0; j<sItems.count; j++) {
            NSDictionary *sitem = sItems[j];
            NSNumber *isShowLine = sitem[@"isShowLine"];
            CRItemCellView *sView = [[CRItemCellView alloc] initWithFrame:CGRectMake(0, 64*j, view.width, 64) isShowLine:[isShowLine isEqual:@1]];
            sView.tag = [sitem[@"tag"] integerValue];
            [sView configViewWithTitle:sitem[@"title"] icon:sitem[@"icon"] isGraying:[sitem[@"title"] isEqualToString: @"Area Set"]];
            [view addSubview:sView];
            sView.userInteractionEnabled = YES;
            
            if ([sitem[@"tag"] integerValue] == 1007) {
                UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(item5Tap:)];
                tap.numberOfTapsRequired = 5;
                [sView addGestureRecognizer: tap];
            }else{
                [sView addGestureRecognizer: [[UITapGestureRecognizer alloc]initWithTarget: self action:@selector(itemTap:)]];
            }
        }
        [self addSubview:view];
    }
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)itemTap:(UITapGestureRecognizer*)sender
{
    if ([self.delegate respondsToSelector:@selector(crDeviceItemsViewDelegateClick:)]) {
        [self.delegate crDeviceItemsViewDelegateClick:sender.view.tag];
    }
}

- (void)item5Tap:(UITapGestureRecognizer*)sender
{
    if ([self.delegate respondsToSelector:@selector(crDeviceItemsViewDelegate5Click:)]) {
        [self.delegate crDeviceItemsViewDelegate5Click:sender.view.tag];
    }
}

#pragma mark - Network Requests


#pragma mark - Public Methods
- (void)configView
{
    
}

#pragma mark - Private Methods


#pragma mark - Setters


#pragma mark - Getters
- (NSArray*)mData
{
    if (!_mData) {
        _mData = [[NSArray alloc] initWithObjects:@{
            @"items": @[
                @{
                    @"icon": @"retrieval_set",
                    @"title": @"Retrieval Set",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1000
                },
                @{
                    @"icon": @"area",
                    @"title": @"Pool Set",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1001
                },
                @{
                    @"icon": @"mode_info",
                    @"title": @"Mode Info",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1002
                },
            ]
        },@{
            @"items": @[
                @{
                    @"icon": @"device_information",
                    @"title": @"Device Information",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1003
                },
                @{
                    @"icon": @"sub_devices",
                    @"title": @"Devices",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1004
                },
                @{
                    @"icon": @"consumable_mgmt",
                    @"title": @"Consumable Mgmt",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1009
                },
                @{
                    @"icon": @"wifi",
                    @"title": @"Network Configuration",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1005
                },
            ]
        },@{
            @"items": @[
                @{
                    @"icon": @"instructions_foruse",
                    @"title": @"Instructions for Use",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1006
                },
                @{
                    @"icon": @"firmware_update",
                    @"title": @"Firmware Update",
                    @"subTitle": @"",
                    @"isShowLine": @1,
                    @"tag": @1007
                },
                @{
                    @"icon": @"factory_reset",
                    @"title": @"Factory Reset",
                    @"subTitle": @"",
                    @"isShowLine": @0,
                    @"tag": @1008
                },
            ]
        }, nil];
    }
    return _mData;
}



@end
