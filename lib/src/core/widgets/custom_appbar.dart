import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:vitaloria/src/core/theme/light.dart';

AppBar customAppBar(
  BuildContext context, {
  required Widget title,
  List<Widget>? actions,
  double elevation = 8,
  Color appBarColor = kAppBarColor,
  bool centerTitle = false,
}) {
  final theme = Theme.of(context);
  return AppBar(
    title: title,
    centerTitle: centerTitle,
    actions: actions,
    elevation: elevation,
    backgroundColor: appBarColor,
    toolbarHeight: 79.h,
    systemOverlayStyle: SystemUiOverlayStyle.dark,
    titleTextStyle: theme.textTheme.titleSmall,
    iconTheme: IconThemeData(color: theme.disabledColor),
  );
}
