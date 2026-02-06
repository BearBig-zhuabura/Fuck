//
//  WPImagePickerUtil.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import <UIKit/UIKit.h>
#import <Photos/Photos.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 图片选择器类型（控制弹窗选项）
typedef NS_ENUM(NSInteger, WPImagePickerType) {
    WPImagePickerTypePhotoOnly,    // 仅选择图片
    WPImagePickerTypeCameraOnly,   // 仅拍摄
    WPImagePickerTypeBoth          // 两者都有
};

/// 图片选择结果回调
typedef void(^WPImagePickerCompletion)(UIImage * _Nullable image, NSError * _Nullable error);

@interface WPImagePickerUtil : NSObject <UIImagePickerControllerDelegate, UINavigationControllerDelegate>

/// 单例方法
+ (instancetype)sharedInstance;

/// 展示图片选择弹窗
/// @param vc 展示弹窗的控制器
/// @param type 选择器类型
/// @param completion 选择结果回调
- (void)showImagePickerSheetFromViewController:(UIViewController *)vc
                                          type:(WPImagePickerType)type
                                    completion:(WPImagePickerCompletion)completion;

@end

NS_ASSUME_NONNULL_END
