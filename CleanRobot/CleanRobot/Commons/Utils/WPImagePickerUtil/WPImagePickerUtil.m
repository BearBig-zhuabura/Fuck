//
//  WPImagePickerUtil.m
//  CleanRobot
//
//  Created by weaponChen on 2026/1/31.
//

#import "WPImagePickerUtil.h"
#import <MobileCoreServices/MobileCoreServices.h>

@interface WPImagePickerUtil ()
/// 结果回调
@property (nonatomic, copy) WPImagePickerCompletion completion;
/// 当前展示的控制器
@property (nonatomic, weak) UIViewController *presentingVC;
/// 图片选择器
@property (nonatomic, strong) UIImagePickerController *imagePicker;
@end

@implementation WPImagePickerUtil

#pragma mark - 单例
+ (instancetype)sharedInstance
{
    static WPImagePickerUtil *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
        instance.imagePicker = [[UIImagePickerController alloc] init];
        instance.imagePicker.allowsEditing = NO;
        instance.imagePicker.delegate = instance;
    });
    return instance;
}

#pragma mark - 对外核心方法
- (void)showImagePickerSheetFromViewController:(UIViewController *)vc
                                          type:(WPImagePickerType)type
                                    completion:(WPImagePickerCompletion)completion
{
    self.presentingVC = vc;
    self.completion = completion;
    
    // 创建ActionSheet弹窗
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:nil
                                                                             message:nil
                                                                      preferredStyle:UIAlertControllerStyleActionSheet];
    
    // 根据类型添加选项
    if (type == WPImagePickerTypePhotoOnly || type == WPImagePickerTypeBoth) {
        UIAlertAction *photoAction = [UIAlertAction actionWithTitle:@"Photo Album"
                                                             style:UIAlertActionStyleDefault
                                                           handler:^(UIAlertAction * _Nonnull action) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self requestPhotoLibraryPermissionWithCompletion:^(BOOL granted) {
                    if (granted) {
                        [self presentPhotoPicker];
                    } else {
                        if (self.completion) {
                            NSError *error = [NSError errorWithDomain:@"WPImagePicker"
                                                                 code:-1
                                                             userInfo:@{NSLocalizedDescriptionKey: @"相册权限未开启，请前往设置开启"}];
                            self.completion(nil, error);
                        }
                    }
                }];
            });
        }];
        [alertController addAction:photoAction];
    }
    
    if (type == WPImagePickerTypeCameraOnly || type == WPImagePickerTypeBoth) {
        UIAlertAction *cameraAction = [UIAlertAction actionWithTitle:@"Take Photo"
                                                             style:UIAlertActionStyleDefault
                                                           handler:^(UIAlertAction * _Nonnull action) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self requestCameraPermissionWithCompletion:^(BOOL granted) {
                    if (granted) {
                        [self presentCameraPicker];
                    } else {
                        if (self.completion) {
                            NSError *error = [NSError errorWithDomain:@"WPImagePicker"
                                                                 code:-2
                                                             userInfo:@{NSLocalizedDescriptionKey: @"相机权限未开启，请前往设置开启"}];
                            self.completion(nil, error);
                        }
                    }
                }];
            });
        }];
        [alertController addAction:cameraAction];
    }
    
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"Cancel"
                                                           style:UIAlertActionStyleCancel
                                                         handler:^(UIAlertAction * _Nonnull action) {
        if (self.completion) {
            self.completion(nil, nil);
        }
    }];
    [alertController addAction:cancelAction];
    
    if (alertController.popoverPresentationController) {
        alertController.popoverPresentationController.sourceView = vc.view;
        alertController.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(vc.view.bounds),
                                                                              CGRectGetMidY(vc.view.bounds),
                                                                              0, 0);
        alertController.popoverPresentationController.permittedArrowDirections = 0;
    }

    [vc presentViewController:alertController animated:YES completion:nil];
}

#pragma mark - 权限请求
/// 请求相册权限
- (void)requestPhotoLibraryPermissionWithCompletion:(void(^)(BOOL granted))completion
{
    PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatusForAccessLevel:PHAccessLevelReadWrite];
    if (status == PHAuthorizationStatusAuthorized) {
        completion(YES);
        return;
    } else if (status == PHAuthorizationStatusDenied || status == PHAuthorizationStatusRestricted) {
        completion(NO);
        return;
    }
    
    [PHPhotoLibrary requestAuthorizationForAccessLevel:PHAccessLevelReadWrite
                                          handler:^(PHAuthorizationStatus status) {
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(status == PHAuthorizationStatusAuthorized);
        });
    }];
}

/// 请求相机权限
- (void)requestCameraPermissionWithCompletion:(void(^)(BOOL granted))completion
{
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if (status == AVAuthorizationStatusAuthorized) {
        completion(YES);
        return;
    } else if (status == AVAuthorizationStatusDenied || status == AVAuthorizationStatusRestricted) {
        completion(NO);
        return;
    }
    
    [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo
                                     completionHandler:^(BOOL granted) {
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(granted);
        });
    }];
}

#pragma mark - 展示选择器
/// 展示相册选择器
- (void)presentPhotoPicker
{
    if (!self.presentingVC) return;
    
    // 仅修改必要属性，避免重复初始化
    self.imagePicker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
//    self.imagePicker.mediaTypes = @[(NSString *)kUTTypeImage];
    // 立即展示，避免额外延迟
    [self.presentingVC presentViewController:self.imagePicker animated:YES completion:nil];
}

/// 展示相机选择器
- (void)presentCameraPicker
{
    if (!self.presentingVC) return;
    
    // 检查设备是否有相机
    if (![UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
        if (self.completion) {
            NSError *error = [NSError errorWithDomain:@"WPImagePicker"
                                                 code:-3
                                             userInfo:@{NSLocalizedDescriptionKey: @"设备无相机功能"}];
            self.completion(nil, error);
        }
        return;
    }
    
    self.imagePicker.sourceType = UIImagePickerControllerSourceTypeCamera;
//    self.imagePicker.mediaTypes = @[(NSString *)kUTTypeImage];
    [self.presentingVC presentViewController:self.imagePicker animated:YES completion:nil];
}

#pragma mark - UIImagePickerControllerDelegate
- (void)imagePickerController:(UIImagePickerController *)picker
didFinishPickingMediaWithInfo:(NSDictionary<UIImagePickerControllerInfoKey,id> *)info
{
    [picker dismissViewControllerAnimated:YES completion:^{
        UIImage *image = info[UIImagePickerControllerOriginalImage];
        if (self.completion) {
            self.completion(image, nil);
        }
        // 清空回调避免循环引用
        self.completion = nil;
    }];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker
{
    [picker dismissViewControllerAnimated:YES completion:^{
        if (self.completion) {
            self.completion(nil, nil);
        }
        self.completion = nil;
    }];
}

@end
