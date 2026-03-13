//
//  Macro_Color.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#ifndef Macro_Color_h
#define Macro_Color_h

#define COLOR_ALPHA(R,G,B,A)        [UIColor colorWithRed:R/255.0 green:G/255.0 blue:B/255.0 alpha:A]
#define COLOR(R,G,B)                [UIColor colorWithRed:R/255.0 green:G/255.0 blue:B/255.0 alpha:1]
//随机颜色
#define Color_arc4Random [UIColor colorWithRed:arc4random_uniform(256)/255.0 green:arc4random_uniform(256)/255.0 blue:arc4random_uniform(256)/255.0 alpha:1.0]

/*********************************************************************************/
/*             基本颜色                */
/*********************************************************************************/
#define Color_MainBg2               [UIColor colorWithHexString:@"#A7A7A7"]      //主背景色
#define Color_NaviBg                [UIColor colorWithHexString:@"#F7F7F7"]      //app导航栏背景色
#define Color_MainBg                [UIColor colorWithHexString:@"#F7F7F7"]      //主背景色
#define Color_MainText              [UIColor colorWithHexString:@"#333333"]      //标题、正文等主要文字
#define Color_SubText               [UIColor colorWithHexString:@"#666666"]      //辅助、默认等主要文字
#define Color_TipText               [UIColor colorWithHexString:@"#999999"]      //提示性文字
#define Color_Line                  [UIColor colorWithHexString:@"#F0F0F0"]      //分割线
#define Color_viewBg                [UIColor colorWithHexString:@"#CCCCCC"]      //view背景色

/*********************************************************************************/
/*             APP内基本配色              */
/*********************************************************************************/
#define Color_Theme_131F27          [UIColor colorWithHexString:@"#131F27"]
#define Color_Theme_131F27_4        [UIColor colorWithHexString:@"#131f27" alpha: 0.04]
#define Color_Theme_131F27_10       [UIColor colorWithHexString:@"#131f27" alpha: 0.1]
#define Color_Theme_131F27_40       [UIColor colorWithHexString:@"#131f27" alpha: 0.4]
#define Color_Theme_FF4433          [UIColor colorWithHexString:@"#FF4433"]
#define Color_Theme_FF4433_10       [UIColor colorWithHexString:@"#FF4433" alpha: 0.1]
#define Color_Theme_FF4433_40       [UIColor colorWithHexString:@"#FF4433" alpha: 0.4]

#define Color_Theme_EB813B          [UIColor colorWithHexString:@"#EB813B"]
#define Color_Theme_CFE9EF          [UIColor colorWithHexString:@"#CFE9EF"]
#define Color_Theme_CDE3A6          [UIColor colorWithHexString:@"#CDE3A6"]
#define Color_Theme_F6C7A7          [UIColor colorWithHexString:@"#F6C7A7"]
#define Color_Theme_34C759          [UIColor colorWithHexString:@"#34C759"]

#define Color_Theme_3C411A         [UIColor colorWithHexString:@"#3C411A"]

/*********************************************************************************/
/*            系统基础颜色宏定义              */
/*********************************************************************************/
#define Color_Clear                 [UIColor clearColor]
#define Color_Black                 [UIColor blackColor]
#define Color_White                 [UIColor whiteColor]
#define Color_Red                   [UIColor redColor]
#define Color_Yellow                [UIColor yellowColor]
#define Color_Blue                  [UIColor blueColor]
#define Color_Green                 [UIColor greenColor]
#define Color_Gray                  [UIColor grayColor]
#define Color_Random                [UIColor randomColor]      //随机颜色

#endif /* Macro_Color_h */
