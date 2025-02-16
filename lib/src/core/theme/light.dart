import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const kWhiteColor = Colors.white;
const kDisabledColor = Color(0xffC3C3C3);
const kCustomGrey = Color(0xff8C8385);
const kLightGrey = Color(0xffE6E6E6);
const kSkinColor = Color(0xffEDC0BD);
const kCustomRed = Color(0xffEB4335);
const kBurgundy = Color(0xff870A00);
const kMustard = Color(0xffFFD160);
const kPink = Color(0xffD175AF);
const kCustomPurple = Color(0xff601B49);
const kLightPink = Color(0xffFFE5F0);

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
  appBarTheme: AppBarTheme(
    // backgroundColor: kWhiteColor,
    elevation: 8,
    
    color: kWhiteColor,
    surfaceTintColor: kWhiteColor,
    shadowColor: const Color.fromARGB(86, 158, 158, 158)
  ),
  dialogBackgroundColor: kLightPink,
  fontFamily: 'Poppins',
  textTheme: TextTheme(
    titleMedium: TextStyle(
      fontSize: 20.sp,
      color: kPink,
      fontWeight: FontWeight.w500,
    ),
    titleSmall: TextStyle(
      fontSize: 14.sp,
      color: kCustomPurple,
      fontWeight: FontWeight.w500
    ),
    headlineMedium: TextStyle(
      fontSize: 14.sp,
      color: kPink,
      fontWeight: FontWeight.w300,
    ),
    labelLarge: TextStyle(
      fontSize: 13.sp,
      color: kCustomPurple,
      fontWeight: FontWeight.w500,
    ),
    labelMedium: TextStyle(
      fontSize: 12.sp,
      color: kDisabledColor,
      fontWeight: FontWeight.w500
    ),
    labelSmall: TextStyle(
      fontSize: 11.sp,
      color: kDisabledColor,
      fontWeight: FontWeight.w500
    )
  )
);