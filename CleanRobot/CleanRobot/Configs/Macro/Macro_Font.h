//
//  Macro_Font.h
//  CleanRobot
//
//  Created by weaponChen on 2026/1/11.
//

#ifndef Macro_Font_h
#define Macro_Font_h


//默认字号
#define TitleFontSize          16 //主标题
#define SubTitleFontSize       14 //副标题
#define TipTitleFontSize       12 //提示标题

#define FontSize12              12
#define FontSize14              14
#define FontSize16              16
#define FontSize18              18
#define FontSize20              20
#define FontSize24              24
#define FontSize28              28
#define FontSize40              40
#define FontSize44              44
#define FontSize50              50

/*********************************************************************************/
/*               系统字体             */
/*********************************************************************************/

#define PoppinsFontRegular(fontSize)\
({ \
    UIFont *font = [UIFont fontWithName:@"Poppins-Regular" size:fontSize];\
    (font);\
})

#define PoppinsFontLight(fontSize)\
({ \
    UIFont *font = [UIFont fontWithName:@"Poppins-Light" size:fontSize];\
    (font);\
})

#define PoppinsFontSemiBold(fontSize)\
({ \
    UIFont *font = [UIFont fontWithName:@"Poppins-SemiBold" size:fontSize];\
    (font);\
})

#define PoppinsFontMedium(fontSize)\
({ \
    UIFont *font = [UIFont fontWithName:@"Poppins-Medium" size:fontSize];\
    (font);\
})

#define PoppinsFontBold(fontSize)\
({ \
    UIFont *font = [UIFont fontWithName:@"Poppins-Bold" size:fontSize];\
    (font);\
})



/*********************************************************************************/
/*               导入的字体             */
/*********************************************************************************/


#endif /* Macro_Font_h */
