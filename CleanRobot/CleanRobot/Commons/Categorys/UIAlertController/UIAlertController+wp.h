//
//  UIAlertController+wp.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/27.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIAlertController (wp)

/**
 创建只有一个默认action的alertView
 */
+ (void)wp_alertAviewWithTarget:(id)target
                  andAlertTitle:(NSString *)aTitle
                     andMessage:(NSString *)message
          andDefaultActionTitle:(NSString *)dTitle
                        Handler:(void(^)(UIAlertAction *action))handler
                     completion:(void(^)(void))completion;


/**
 创建有一个 default 和 cancel 的alertView
 */
+ (void)wp_alertAviewWithTarget:(id)target
                  andAlertTitle:(NSString *)aTitle
                     andMessage:(NSString *)message
          andDefaultActionTitle:(NSString *)dTitle
                       dHandler:(void(^)(UIAlertAction *action))dhandler
           andCancelActionTitle:(NSString *)cTitle
                       cHandler:(void(^)(UIAlertAction *action))chandler
                     completion:(void(^)(void))completion;


/**
创建拍照 相册 actionSheet
*/
+ (void)wp_alertAviewWithTarget:(id)target
        andAlertTitle:(NSString *)aTitle
           andMessage:(NSString *)message
andtakePhotoActionTitle:(NSString *)takePhotoTitle
             takePhotoHandler:(void(^)(UIAlertAction *action))takePhotohandler
andAlbumActionTitle:(NSString *)albumTitle
albumHandler:(void(^)(UIAlertAction *action))albumhandler
 andCancelActionTitle:(NSString *)cTitle
             cHandler:(void(^)(UIAlertAction *action))chandler
           completion:(void(^)(void))completion;

/**
创建拍照 actionSheet
*/
+ (void)wp_alertAviewWithTarget:(id)target
        andAlertTitle:(NSString *)aTitle
           andMessage:(NSString *)message
andtakePhotoActionTitle:(NSString *)takePhotoTitle
             takePhotoHandler:(void(^)(UIAlertAction *action))takePhotohandler
 andCancelActionTitle:(NSString *)cTitle
             cHandler:(void(^)(UIAlertAction *action))chandler
           completion:(void(^)(void))completion;


@end

NS_ASSUME_NONNULL_END
