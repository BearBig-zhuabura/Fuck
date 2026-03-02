//
//  Macro_Notification.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#ifndef Macro_Notification_h
#define Macro_Notification_h

/*********************************************************************************/
/*               通知相关                */
/*********************************************************************************/
#define NotificationCenter [NSNotificationCenter defaultCenter]

/// 语言切换通知名称
#define kAppLanguageDidChangeNotification   @"kAppLanguageDidChangeNotification"

///获取到设备信息通知
#define kDeviceBaseInfoNotification   @"kDeviceBaseInfoNotification"

///获取到设备切换模式信息通知
#define kDeviceSetModeNotification   @"kDeviceSetModeNotification"

#endif /* Macro_Notification_h */
