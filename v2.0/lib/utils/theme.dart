// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

ThemeData basicTheme() {
  TextTheme _basicTextTheme(TextTheme base) {
    return base.copyWith(
        headlineSmall: base.headlineSmall!.copyWith(
          fontFamily: 'poppins',
          fontSize: ScreenUtil().setSp(16.0),
          fontWeight: FontWeight.w600,
          color: Color.fromARGB(255, 255, 190, 0),
        ),
        titleMedium: base.titleMedium!.copyWith(
          fontFamily: 'poppins',
          fontSize: ScreenUtil().setSp(16.0),
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
        titleSmall: base.titleMedium!.copyWith(
          fontFamily: 'poppins',
          fontSize: ScreenUtil().setSp(14.0),
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
        titleLarge: base.titleLarge!.copyWith(
          fontFamily: 'poppins',
          fontSize: ScreenUtil().setSp(14.0),
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
        headlineMedium: base.headlineSmall!.copyWith(
          fontFamily: 'poppins',
          fontSize: ScreenUtil().setSp(15.0),
          fontWeight: FontWeight.w400,
          color: Colors.blueGrey,
        ),
        displaySmall: base.headlineSmall!.copyWith(
          fontFamily: 'poppins',
          fontSize: ScreenUtil().setSp(24.0),
          color: Colors.grey,
        ),
        bodySmall: base.bodySmall!.copyWith(
          color: Color(0xFFCCC5AF),
        ),
        bodyMedium: base.bodyMedium!.copyWith(color: Color(0xFF807A6B)));
  }

  final ThemeData base = ThemeData.light();
  return base.copyWith(
      textTheme: _basicTextTheme(base.textTheme),
      //textTheme: Typography().white,
      primaryColor: Color.fromARGB(255, 255, 190, 0),
      //primaryColor: Color(0xff4829b2),
      indicatorColor: Color(0xFF807A6B),
      scaffoldBackgroundColor: Color(0xFFF5F5F5),
      iconTheme: IconThemeData(
        color: Colors.white,
        size: ScreenUtil().setSp(30.0),
      ),
      tabBarTheme: base.tabBarTheme.copyWith(
        labelColor: Color.fromARGB(255, 255, 190, 0),
        unselectedLabelColor: Colors.grey,
      ),
      colorScheme: ColorScheme.fromSwatch()
          .copyWith(secondary: Color.fromARGB(255, 255, 190, 0))
          .copyWith(surface: Colors.white));
}
