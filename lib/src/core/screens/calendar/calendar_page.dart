import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vitaloria/src/core/theme/light.dart';
import 'package:vitaloria/src/core/utils/show_custom_bottom_sheet.dart';
import 'package:vitaloria/src/core/widgets/custom_appbar.dart';
import 'package:vitaloria/src/core/widgets/follow_up/follow_up.dart';

@RoutePage()
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        context,
        centerTitle: true,
        title: const Text('Calendario'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 25.0.w),
            child: SvgPicture.asset(
              'assets/images/svg/notifications.svg',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          children: [
            Text(
              'Calendar',
            ),
            ElevatedButton(
              onPressed: () async {
                await showCustomBottomSheet(
                  context: context,
                  child: FollowUp(),
                  backgroundColor: kLightPink,
                );
              },
              child: Text(
                'Seguimiento',
              ),
            )
          ],
        ),
      ),
    );
  }
}
