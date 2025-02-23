import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Future<void> showCustomBottomSheet({
  required BuildContext context,
  required Widget child,
  void Function()? moreActions,
  Color? backgroundColor,
}) async {
  final ThemeData theme = Theme.of(context);

  if (moreActions != null) moreActions();
  await showModalBottomSheet(
    backgroundColor: backgroundColor ?? theme.scaffoldBackgroundColor,
    isDismissible: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(15.r),
      ),
    ),
    context: context,
    builder: (context) {
      return child;
    },
  );
}
