//
//  WPSegmented.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/20.
//

#import "WPSegmentedControl.h"

@interface WPSegmentedControl()

@property(nonatomic, strong) NSMutableArray<UIButton *> *segmentButtons;
@property(nonatomic, strong)UIColor *selectedBgColor;
@property(nonatomic, strong)UIColor *selectedColor;
@property(nonatomic, strong)UIColor *normalColor;
@property(nonatomic, strong)UIFont *titleFont;
@property(nonatomic, assign)CGFloat radios;
@end

@implementation WPSegmentedControl

#pragma mark - Life Cycle

- (instancetype)initWithFrame:(CGRect)frame radios:(CGFloat)radios selectedBgColor:(UIColor *)selectedBgColor selectedColor:(UIColor *)selectedColor
{
    self = [super initWithFrame:frame];
    if (self) {
        _selectedSegmentIndex = 0;
        _selectedBgColor = selectedBgColor;
        _selectedColor = selectedColor;
        _normalColor = Color_Theme_131F27_40;
        _titleFont = PoppinsFontRegular(FontSize16);
        _radios = radios;
        _segmentButtons = [NSMutableArray array];
        self.backgroundColor = Color_Theme_131F27_4;
        self.layer.cornerRadius = _radios;
        self.layer.masksToBounds = YES;
        [self layoutCustomViews];
    }
    return self;
}


#pragma mark - Layout SubViews

- (void)layoutSubviews
{
    [super layoutSubviews];
    [self layoutCustomViews];
}

- (void)layoutCustomViews
{
    // 移除旧视图
    [self.segmentButtons makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [self.segmentButtons removeAllObjects];
    
    // 创建分段按钮
    CGFloat p = self.height > 32 ? 4:2;
    CGFloat buttonWidth = (self.width - p*2) / self.segmentTitles.count;
    for (NSInteger i = 0; i < self.segmentTitles.count; i++) {
        NSDictionary *item = self.segmentTitles[i];
        UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
        button.frame = CGRectMake(i * buttonWidth + p, p, buttonWidth, self.height - p*2);
        [button setTitle:item[@"title"] forState:UIControlStateNormal];
        [button setTitleColor:self.normalColor forState:UIControlStateNormal];
        [button setTitleColor:self.selectedColor forState:UIControlStateSelected];
        button.titleLabel.font = self.titleFont;
        if (![item[@"icon"] isEqualToString:@""]) {
            [button setImage:Image(item[@"icon"]) forState:UIControlStateNormal];
            [button setImageAndTitleWithSpace:6];
        }
        button.tag = i;
        button.layer.cornerRadius =self.height > 32 ? self.radios: (self.height - p*2)/2;
        button.layer.masksToBounds = YES;
        [button addTarget:self action:@selector(segmentButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:button];
        [self.segmentButtons addObject:button];
    }
    
    [self updateSelection];
}


#pragma mark - System Delegate


#pragma mark - Custom Delegate


#pragma mark - Event Response
- (void)segmentButtonTapped:(UIButton *)sender
{
    [UIView animateWithDuration:0.1 animations:^{
        sender.transform = CGAffineTransformMakeScale(0.95, 0.95);
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.1 animations:^{
            sender.transform = CGAffineTransformIdentity;
        } completion:^(BOOL finished) {
            self.selectedSegmentIndex = sender.tag;
            [self sendActionsForControlEvents:UIControlEventValueChanged];
            
            if ([self.delegate respondsToSelector:@selector(WPSegmentedControlDelegateTap)]) {
                [self.delegate WPSegmentedControlDelegateTap];
            }
            
        }];
    }];
}

#pragma mark - Network Requests


#pragma mark - Public Methods


#pragma mark - Private Methods


- (void)setSelectedSegmentIndex:(NSInteger)selectedSegmentIndex
{
    if (_selectedSegmentIndex != selectedSegmentIndex) {
        _selectedSegmentIndex = selectedSegmentIndex;
        [self updateSelection];
    }
}

- (void)updateSelection
{
    [UIView animateWithDuration:0.25 animations:^{
        for (UIButton *button in self.segmentButtons) {
            button.selected = (button.tag == self.selectedSegmentIndex);
            if (button.selected) {
                [button setBackgroundColor:self.selectedBgColor];
            } else {
                [button setBackgroundColor:Color_Clear];
            }
        }
    }];
}


#pragma mark - Setters
- (void)setSegmentTitles:(NSArray *)segmentTitles
{
    _segmentTitles = segmentTitles;
    [self layoutCustomViews];
}

- (void)setSelectedColor:(UIColor *)selectedColor
{
    _selectedColor = selectedColor;
}

- (void)setRadios:(CGFloat)radios
{
    _radios = radios;
}

#pragma mark - Getters



@end
