import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vitaloria/src/core/screens/calendar/widget/calendar.dart';
import 'package:vitaloria/src/core/widgets/custom_appbar.dart';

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
        child: CustomCalendar(),
      ),
    );
  }
}
