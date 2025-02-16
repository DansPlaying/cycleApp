import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

AppBar customAppBar(
  BuildContext context, {
  required Widget title,
  List<Widget>? actions,
  bool centerTitle = false,
}) {
  final theme = Theme.of(context);
  return AppBar(
    title: title,
    centerTitle: centerTitle,
    actions: actions,
    backgroundColor: theme.scaffoldBackgroundColor,
    toolbarHeight: 80.h,
    systemOverlayStyle: SystemUiOverlayStyle.dark,
    titleTextStyle: theme.textTheme.titleSmall,
    iconTheme: IconThemeData(color: theme.disabledColor),
  );
}
