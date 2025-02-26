import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NavBarItem extends StatelessWidget {
  const NavBarItem({
    super.key,
    required this.isSelected,
    required this.assetSvg,
    required this.text,
  });
  final bool isSelected;
  final String text;
  final String assetSvg;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      children: [
        SvgPicture.asset(
          'assets/images/svg/$assetSvg',
          height: 30.h,
          colorFilter: ColorFilter.mode(
            isSelected ? theme.colorScheme.primary : theme.disabledColor,
            BlendMode.srcIn,
          ),
        ),
        SizedBox(
          height: 15.h,
        ),
        Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isSelected ? theme.colorScheme.primary : theme.disabledColor,
          ),
        )
      ],
    );
  }
}
