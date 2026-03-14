//
//  Macro_UserDefaults.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#ifndef Macro_UserDefaults_h
#define Macro_UserDefaults_h

//存储用户偏好设置
#define WPSetUserDefaults(object, key)                                                                                                 \
({                                                                                                                                             \
NSUserDefaults * defaults = [NSUserDefaults standardUserDefaults];                                                                         \
[defaults setObject:object forKey:key];                                                                                                    \
[defaults synchronize];                                                                                                                    \
})

//获取用户偏好设置
#define WPGetUserDefaults(key) [[NSUserDefaults standardUserDefaults] objectForKey:key]

//删除用户偏好设置
#define WPRemoveUserDefaults(key)                                         \
({                                                                          \
NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];       \
[defaults removeObjectForKey:_key];                                     \
[defaults synchronize];                                                 \
})

//清除用户偏好设置
#define WPRemoveAllUserDefaults  [[NSUserDefaults standardUserDefaults] removePersistentDomainF


/*********************************************************************************/
/*               NSUserDefaults键名                */
/*********************************************************************************/
#define WP_FirstInstallApp           @"WP_FirstInstallApp"            //初次安装App
#define WP_FirstAuthBluetooth        @"WP_FirstAuthBluetooth"         //初次授权蓝牙
#define WP_Language                  @"WP_Language"                   //语言
#define WP_LanguageValue             @"WP_LanguageValue"              //语言value

#define WP_DefaultDomainName         @"WP_DefaultDomainName"          //域名更改
#define WP_DefaultImageDomainName    @"WP_DefaultImageDomainName"     //图片域名更改
#define WP_Token                     @"WP_Token"                      //token
#define WP_Token_Type                @"WP_Token_Type"                 //token——type
#define WP_Expires                   @"WP_Expires"                    //token过期时间
#define WP_NewWork                   @"WP_NewWork"                    //当前网络情况
//用户相关
#define WP_Account                   @"WP_Account"                    //登录账号
#define WP_UserPwd                   @"WP_UserPwd"                    //密码
#define WP_UserId                    @"WP_UserId"                     //当前登录账号id
#define WP_UserCode                  @"WP_UserCode"                   //当前登录账号code
#define WP_LoginType                 @"WP_LoginType"                  //登录类型
#define WP_RealName                  @"WP_RealName"                   //真实姓名
#define WP_UserHeadImg               @"WP_UserHeadImg"                //用户头像

#define WP_CountryName               @"WP_CountryName"                //根据SIM卡的ISO获取到的国家名称
#define WP_CountryCode               @"WP_CountryCode"                //根据SIM卡的ISO获取到的国家国际编码
#define WP_CountryID                 @"WP_CountryID"                  //根据SIM卡的ISO获取到的国家ID

//地理位置
#define WP_LocationCoordinate_lat    @"WP_LocationCoordinate_lat"     //纬度
#define WP_LocationCoordinate_lon    @"WP_LocationCoordinate_lon"     //经度
#define WP_LocationP                 @"WP_LocationP"                  //省
#define WP_LocationC                 @"WP_LocationC"                  //市
#define WP_LocationD                 @"WP_LocationD"                  //区
#define WP_LocationAddress           @"WP_LocationAddress"            //市·区


#endif /* Macro_UserDefaults_h */
