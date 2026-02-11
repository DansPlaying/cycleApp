import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cycleapp/src/core/theme/light.dart';

class CustomInputsProfile extends StatelessWidget {
  final String title;
  final String svgRoute;
  final TextEditingController controller;
  final bool hasFocus;
  final FocusNode focusNode;
  final bool enabled;
  const CustomInputsProfile({
    super.key,
    required this.title,
    required this.controller,
    required this.hasFocus,
    required this.svgRoute,
    required this.focusNode,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: hasFocus ? theme.scaffoldBackgroundColor : kBgDisabledInput,
        borderRadius: BorderRadius.circular(25.r),
        border: Border.all(
          color: hasFocus ? theme.colorScheme.primary : kTransparent,
          width: 2
        )
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          style: theme.textTheme.titleMedium!.copyWith(
            color: enabled && hasFocus ? kCustomPurple : kDisableInput,
          ),
          decoration: InputDecoration(
            labelText: title,
            fillColor: kDisableInput,
            focusColor: kWhiteColor,
            border: InputBorder.none,
            labelStyle: theme.textTheme.labelMedium!.copyWith(
              fontWeight: FontWeight.w300,
              color: kDisableInput,
            ),
            icon: SizedBox(
              width: 60,
              child: Row(
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 15),
                    child: SvgPicture.asset(
                      colorFilter: ColorFilter.mode(
                        hasFocus ? theme.colorScheme.primary : kDisableInput,
                        BlendMode.srcIn,
                      ),
                      svgRoute,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 15),
                    child: Container(
                      width: 2,
                      height: 34,
                      color: hasFocus ? theme.colorScheme.primary : kDisableInput,
                    ),
                  ),
                ],
              ),
            ),
            contentPadding: EdgeInsets.only(top: 8, bottom: 4),
          ),
        ),
      ),
    );

    // Container(
    //   height: 55,
    //   decoration: BoxDecoration(
    //     color: hasFocus ? theme.scaffoldBackgroundColor : kBgDisabledInput,
    //     borderRadius: BorderRadius.all(
    //       Radius.circular(25.r),
    //     ),
    //   ),
    //   child: Row(
    //     children: [
    //       Padding(
    //         padding: EdgeInsets.only(left: 15),
    //         child: SvgPicture.asset(
    //           height: 20.w,
    //           width: 20.w,
    //           colorFilter: ColorFilter.mode(
    //             hasFocus ? theme.colorScheme.primary : kDisableInput,
    //             BlendMode.srcIn,
    //           ),
    //           svgRoute,
    //         ),
    //       ),
    //       Padding(
    //         padding: EdgeInsets.symmetric(horizontal: 15),
    //         child: Container(
    //           width: 2,
    //           height: 34,
    //           color: hasFocus ? theme.colorScheme.primary : kDisableInput,
    //         ),
    //       ),
    //       Expanded(
    //         child: Padding(
    //           padding: const EdgeInsets.only(top: 8.0),
    //           child: Column(
    //             crossAxisAlignment: CrossAxisAlignment.start,
    //             children: [
    //               Text(
    //                 title,
    //                 style: theme.textTheme.labelSmall!.copyWith(
    //                   fontWeight: FontWeight.w300,
    //                   color: kDisableInput,
    //                 ),
    //               ),

    //             ],
    //           ),
    //         ),
    //       )
    //     ],
    //   ),
    // );
  }
}
