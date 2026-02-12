import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const kWhiteColor = Colors.white;
const kDisabledColor = Color(0xffC3C3C3);
const kBgImgGrey = Color(0xffD9D9D9);
const kCustomBlack = Color(0xff363132);
const kGreyDailyCalendarText = Color(0xffA4A3A3);
const kBgDisabledInput = Color(0xffDAD8DB);
const kDisableInput = Color(0xff979797);
const kPointGraphColor = Color(0xffC9C7C7);
const kAppBarColor = Color(0xffF8F8F8);
const kCustomGrey = Color(0xff8C8385);
const kLightGrey = Color(0xffE6E6E6);
const kSkinColor = Color(0xffEDC0BD);
const kCustomRed = Color(0xffEB4335);
const kBurgundy = Color(0xff870A00);
const kMustard = Color(0xffFFD160);
const kPink = Color(0xffD175AF);
const kPinkSelection = Color(0xffFFC1EA);
const kCustomPurple = Color(0xff601B49);
const kLightPink = Color(0xffFFE5F0);
const kBlue = Color(0xff18B9FE);
const kCustomGreen = Color(0xff4CAF50);
const kTransparent = Colors.transparent;

final lightTheme = ThemeData(
  useMaterial3: true,
  disabledColor: kDisabledColor,
  focusColor: kPink,
  scaffoldBackgroundColor: kWhiteColor,
  colorScheme: ColorScheme.light().copyWith(
    brightness: Brightness.dark,
    primary: kPink,
    onPrimary: kWhiteColor,
    secondary: kLightPink,
    onSecondary: kWhiteColor,
    error: Colors.redAccent,
    onError: kWhiteColor,
    surface: kWhiteColor,
    onSurface: kPink,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kPink,
      foregroundColor: kWhiteColor,
      shadowColor: const Color.fromARGB(170, 158, 158, 158),
      elevation: 8,
      textStyle: TextStyle(
        color: Colors.white,
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
      ),
      minimumSize: Size(253.w, 65.h),
      padding: EdgeInsets.symmetric(vertical: 10.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
    ),
  ),
  appBarTheme: AppBarTheme(
      // backgroundColor: kWhiteColor,
      elevation: 8,
      centerTitle: true,
      backgroundColor: kWhiteColor,
      surfaceTintColor: kWhiteColor,
      shadowColor: const Color.fromARGB(86, 158, 158, 158)),
  fontFamily: 'Poppins',
  textTheme: TextTheme(
    titleLarge: TextStyle(
      fontSize: 20.sp,
      color: kPink,
      fontWeight: FontWeight.w500,
    ),
    titleMedium: TextStyle(
      fontSize: 15.sp,
      color: kCustomPurple,
      fontWeight: FontWeight.bold,
    ),
    titleSmall: TextStyle(
      fontSize: 14.sp,
      color: kCustomPurple,
      fontWeight: FontWeight.w500,
    ),
    headlineLarge: TextStyle(
        fontSize: 20.sp, fontWeight: FontWeight.bold, color: kCustomPurple),
    headlineMedium: TextStyle(
      fontSize: 14.sp,
      color: kPink,
      fontWeight: FontWeight.w300,
    ),
    bodyMedium: TextStyle(
      fontSize: 16.sp,
      fontWeight: FontWeight.w500,
      color: kWhiteColor,
    ),
    labelLarge: TextStyle(
      fontSize: 13.sp,
      color: kCustomPurple,
      fontWeight: FontWeight.w500,
    ),
    labelMedium: TextStyle(
      fontSize: 12.sp,
      color: kDisabledColor,
      fontWeight: FontWeight.w500,
    ),
    labelSmall: TextStyle(
      fontSize: 11.sp,
      color: kDisabledColor,
      fontWeight: FontWeight.w500,
    ),
    bodySmall: TextStyle(
      fontSize: 10.sp,
      color: kDisabledColor,
      fontWeight: FontWeight.w500,
    ),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: kWhiteColor,
    surfaceTintColor: kWhiteColor,
    titleTextStyle: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: kCustomPurple,
    ),
  ),
);
